# Architecture flow

The numbers match the badges on the [diagram](architecture-diagram.png).

## 1. Provision

1. The operator runs `terraform apply`.
2. Terraform creates the network, then RDS and the EC2 host in parallel, then monitoring.
3. RDS connection details are written to Parameter Store (`/<project>/db/*`).
4. On first boot the EC2 host runs `user-data.sh`: installs MariaDB and git, downloads the RDS certificate bundle, and creates the source database `appdb` with sample data.
5. For the migration, the operator clones the repository onto the host to get the scripts.

## 2. Migrate

```
operator ──start-session──▶ Session Manager ──▶ EC2 source host
                                                   │
                       Parameter Store ◀──GetParameter (endpoint, user, password)
                                                   │
                                     mysqldump appdb (local MariaDB)
                                                   │
                         strip sandbox header + DEFINER clauses
                                                   │
                        mysql ──TLS, port 3306──▶ RDS for MySQL
                                                   │
                         verify-migration.sh: row counts, source vs RDS
```

- The password is passed through the `MYSQL_PWD` environment variable, never on the command line.
- Traffic to RDS is allowed only from `app-sg`, and only on 3306.

## 3. Monitor

```
RDS ──metrics (60 s)──▶ CloudWatch metrics ──▶ dashboard
    ──error / slowquery logs──▶ CloudWatch Logs ──▶ dashboard (slow query table)
    ──Enhanced Monitoring (optional)──▶ RDSOSMetrics log group
CloudWatch alarm ──ALARM / OK──▶ SNS topic ──▶ email
```

## Cutover

The web page on the source host reads `/<project>/app/db-host`, `db-user` and `db-password` from Parameter Store on every request.

```
before:  browser ──port forward──▶ web page ──▶ 127.0.0.1 (MariaDB)
after:   browser ──port forward──▶ web page ──TLS──▶ RDS for MySQL
```

1. Stop writes to the source (in a real system: app maintenance mode).
2. Run `migrate-mariadb-to-rds.sh` (it also creates `appuser` on RDS with the same password), then `verify-migration.sh`.
3. Change `/<project>/app/db-host` to the RDS endpoint. The next page load uses RDS; nothing is restarted.
4. Keep the source read-only until the rollback window closes. Rolling back is setting `db-host` back to `127.0.0.1`.

See the [runbook](../docs/runbook.md) for the full procedure.
