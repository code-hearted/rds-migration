# Screenshots

Evidence for each step, numbered in the order they were taken. Files with the same number belong to the same step. The 📸 markers in the [deployment guide](../docs/deployment.md) show when each one is taken.

Account IDs, user names, the RDS endpoint's unique part and resource IDs (VPC, subnets, security group, DB instance, parameter group) are redacted.

| File | Step | Shows |
|---|---|---|
| `01-terraform-apply.png` | 1. Provision | End of `terraform apply`: *Apply complete! Resources: 36 added* |
| `02-rds-instance.png` | 1. Provision | RDS console: `rds-migration-mysql`, *Available*, `db.t4g.micro` |
| `03-web-before.png` | 2. Migrate and cut over | Web page: grey box, *Local MariaDB on the source host* |
| `04-session-manager.png` | 2. Migrate and cut over | *Not captured yet:* Session Manager shell on the source host |
| `05-migrate.png` | 2. Migrate and cut over | *Not captured yet:* `migrate-mariadb-to-rds.sh` steps 1–5 and *Done* |
| `06-verify.png` | 2. Migrate and cut over | `verify-migration.sh`: every table `OK`, *All tables match.* |
| `07-cutover-command.png` | 2. Migrate and cut over | `aws ssm put-parameter` pointing the page at RDS |
| `07-web-after.png` | 2. Migrate and cut over | Web page: green box, *Amazon RDS for MySQL*, same data |
| `08-alarms.png` | 3. Monitor | CloudWatch: the four `rds-migration-rds-*` alarms, all *OK* |
| `08-generate-load-start.png` | 3. Monitor | `generate-rds-load.sh` starting |
| `08-generate-load-done.png` | 3. Monitor | `generate-rds-load.sh` finished: *Done. Check the CloudWatch dashboard.* |
| `08-dashboard.png` | 3. Monitor | CloudWatch dashboard during the load: IOPS, latency, network and slow queries |
| `08-connections-during-load.png` | 3. Monitor | *Database connections* rising to 1 while the load runs |
| `08-connections-after-load.png` | 3. Monitor | *Database connections* back to 0 when it finishes |
| `09-slow-query-log.png` | 3. Monitor | The dashboard's slow query widget with the `SLEEP(1.2)` queries |
| `10-alarm-email.png` | 3. Monitor | *Not captured yet:* *ALARM* email from SNS (`set-alarm-state` test; confirm the SNS subscription first) |
| `11-smoke-test.png` | 3. Monitor (final check) | *Not captured yet:* `tests/smoke-test.sh --data`, *All checks passed* |
| `12-git-history.png` | Making changes | *Not captured yet:* `git log --oneline --graph --all` |
| `13-terraform-destroy.png` | Clean up | End of `terraform destroy`: *Destroy complete! Resources: 36 destroyed.* |

Take 01–11 before `terraform destroy`. Before sharing new ones, crop or blur account IDs, endpoints, resource IDs and email addresses.
