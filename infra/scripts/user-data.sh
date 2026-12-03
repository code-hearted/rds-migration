#!/bin/bash
# EC2 user data for the source host. Runs once, at first boot.
# Builds the "existing system" to migrate: MariaDB with the appdb database and
# sample data, and a web page that reads its database settings from Parameter
# Store. Plain Bash: Terraform passes it as-is, or paste it into the console's
# "User data" box.
# Log: /var/log/user-data.log
set -euxo pipefail
exec > >(tee -a /var/log/user-data.log) 2>&1

# --- 1. Prerequisites ---------------------------------------------------------
# MariaDB (source database + mysql/mysqldump clients), git, Apache and PHP
dnf install -y mariadb105-server git httpd php php-fpm php-mysqli
systemctl enable --now mariadb

# RDS certificate bundle, so clients can verify the server's TLS certificate
install -d /etc/pki/rds
curl -fsSL https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem \
  -o /etc/pki/rds/global-bundle.pem

# --- 2. Source database: schema and sample data -------------------------------
mysql <<'SQL'
-- Sample source database: customers, products, orders and a reporting view.
-- Uses MariaDB's built-in SEQUENCE engine (seq_1_to_N) to generate rows.

CREATE DATABASE IF NOT EXISTS appdb CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE appdb;

CREATE TABLE customers (
  id         INT UNSIGNED  NOT NULL AUTO_INCREMENT PRIMARY KEY,
  email      VARCHAR(255)  NOT NULL UNIQUE,
  full_name  VARCHAR(120)  NOT NULL,
  created_at DATETIME      NOT NULL
) ENGINE=InnoDB;

CREATE TABLE products (
  id    INT UNSIGNED  NOT NULL AUTO_INCREMENT PRIMARY KEY,
  sku   VARCHAR(32)   NOT NULL UNIQUE,
  name  VARCHAR(120)  NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  stock INT           NOT NULL
) ENGINE=InnoDB;

CREATE TABLE orders (
  id          INT UNSIGNED  NOT NULL AUTO_INCREMENT PRIMARY KEY,
  customer_id INT UNSIGNED  NOT NULL,
  product_id  INT UNSIGNED  NOT NULL,
  quantity    INT           NOT NULL,
  total       DECIMAL(10,2) NOT NULL DEFAULT 0,
  ordered_at  DATETIME      NOT NULL,
  KEY idx_orders_ordered_at (ordered_at),
  CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers (id),
  CONSTRAINT fk_orders_product  FOREIGN KEY (product_id)  REFERENCES products (id)
) ENGINE=InnoDB;

-- Fixed base timestamp keeps the data identical on every run.
SET @base := TIMESTAMP('2026-01-01 00:00:00');

INSERT INTO customers (email, full_name, created_at)
SELECT CONCAT('customer', seq, '@example.com'),
       CONCAT('Customer ', seq),
       @base + INTERVAL seq HOUR
FROM seq_1_to_500;

INSERT INTO products (sku, name, price, stock)
SELECT CONCAT('SKU-', LPAD(seq, 4, '0')),
       CONCAT('Product ', seq),
       ROUND(5 + MOD(seq * 7.31, 95), 2),
       MOD(seq * 17, 200)
FROM seq_1_to_50;

INSERT INTO orders (customer_id, product_id, quantity, ordered_at)
SELECT 1 + MOD(seq * 37, 500),
       1 + MOD(seq * 13, 50),
       1 + MOD(seq, 5),
       @base + INTERVAL seq * 17 MINUTE
FROM seq_1_to_5000;

UPDATE orders o JOIN products p ON p.id = o.product_id
SET o.total = p.price * o.quantity;

CREATE VIEW daily_revenue AS
SELECT DATE(ordered_at) AS day, COUNT(*) AS orders, SUM(total) AS revenue
FROM orders
GROUP BY DATE(ordered_at);
SQL

# --- 3. App user for the web page ----------------------------------------------
# The password is created by Terraform in Parameter Store. Region comes from
# the instance metadata service (IMDSv2).
TOKEN=$(curl -fsS -X PUT http://169.254.169.254/latest/api/token \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
REGION=$(curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/placement/region)

set +x   # don't write the password to the log
# Retry: the instance's IAM credentials can take a moment to be ready at boot.
until APP_PASSWORD=$(aws ssm get-parameter --region "$REGION" \
    --name /rds-migration/app/db-password --with-decryption \
    --query Parameter.Value --output text); do
  echo "Waiting for Parameter Store access..."
  sleep 10
done

# Only what the page needs: read/write rows in appdb, from this host only.
mysql <<SQL
CREATE USER 'appuser'@'127.0.0.1' IDENTIFIED BY '$APP_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON appdb.* TO 'appuser'@'127.0.0.1';
SQL
set -x

# --- 4. Web page ------------------------------------------------------------------
# Reads db-host, db-user and db-password from Parameter Store on every request,
# so changing /rds-migration/app/db-host switches it to another database.
cat > /var/www/html/index.php <<'PHP'
<?php
$region = 'eu-west-2';                         // change if you deployed elsewhere
$prefix = '/rds-migration/app';
$ca     = '/etc/pki/rds/global-bundle.pem';

// Read one value from Parameter Store with the AWS CLI.
function get_parameter($name, $region) {
    $command = 'aws ssm get-parameter --with-decryption --output text'
             . ' --query Parameter.Value'
             . ' --region ' . escapeshellarg($region)
             . ' --name ' . escapeshellarg($name) . ' 2>/dev/null';
    return trim((string) shell_exec($command));
}

$host     = get_parameter("$prefix/db-host", $region);
$user     = get_parameter("$prefix/db-user", $region);
$password = get_parameter("$prefix/db-password", $region);
$is_rds   = ($host !== '127.0.0.1');

$error = null;
$rows  = [];
$version = '';
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
try {
    $db = mysqli_init();
    $flags = 0;
    if ($is_rds) {                             // RDS requires TLS
        $db->ssl_set(null, null, $ca, null, null);
        $flags = MYSQLI_CLIENT_SSL;
    }
    $db->real_connect($host, $user, $password, 'appdb', 3306, null, $flags);
    $version = $db->query('SELECT VERSION()')->fetch_row()[0];
    $result  = $db->query(
        'SELECT p.name, COUNT(*) AS orders, SUM(o.total) AS revenue
           FROM orders o JOIN products p ON p.id = o.product_id
          GROUP BY p.name ORDER BY revenue DESC LIMIT 10');
    $rows = $result->fetch_all(MYSQLI_ASSOC);
} catch (mysqli_sql_exception $e) {
    $error = $e->getMessage();
}

function h($text) { return htmlspecialchars((string) $text, ENT_QUOTES); }
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>appdb</title>
<style>
  body   { font: 13px/1.231 verdana, arial, helvetica, sans-serif; color: #333; margin: 0; padding: 0 16px; }
  #page  { max-width: 640px; margin: 44px auto 57px; text-align: center; }
  h1     { color: #e47911; font-size: 170%; font-weight: normal; margin: 12px 0; }
  p      { line-height: 1.7em; margin: 0; }
  .box   { display: inline-block; margin: 12px 0 24px; padding: 10px 24px; border-radius: 4px; color: #fff;
           background: <?= $is_rds ? '#1d8102' : '#545b64' ?>; }
  .error { background: #d13212; }
  table  { border-collapse: collapse; margin: 0 auto; min-width: 360px; text-align: left; }
  th     { color: #e47911; font-weight: normal; padding: 6px 12px; border-bottom: 1px solid #ccc; }
  td     { padding: 4px 12px; border-bottom: 1px solid #eee; }
  .num   { text-align: right; }
  .note  { margin-top: 24px; color: #777; font-size: 11px; }
</style>
</head>
<body>
<div id="page">
<h1>appdb</h1>
<?php if ($error): ?>
  <div class="box error">
    <p><strong>Cannot connect to <?= h($host) ?></strong></p>
    <p><?= h($error) ?></p>
  </div>
<?php else: ?>
  <p>Top 10 products by revenue</p>
  <div class="box">
    <p><strong><?= $is_rds ? 'Amazon RDS for MySQL' : 'Local MariaDB on the source host' ?></strong></p>
    <p>Host: <?= h($host) ?> &middot; Version: <?= h($version) ?></p>
  </div>
  <table>
    <tr><th>Product</th><th class="num">Orders</th><th class="num">Revenue</th></tr>
    <?php foreach ($rows as $r): ?>
    <tr><td><?= h($r['name']) ?></td><td class="num"><?= h($r['orders']) ?></td><td class="num"><?= h(number_format($r['revenue'], 2)) ?></td></tr>
    <?php endforeach; ?>
  </table>
<?php endif; ?>
<p class="note">Settings read from Parameter Store (<?= h($prefix) ?>/*) on every page load.</p>
</div>
</body>
</html>
PHP

rm -f /var/www/html/index.html
systemctl enable --now php-fpm httpd

echo "User data finished"
