# Screenshots

Evidence for each step, numbered in the order you take them. The 📸 markers in the [deployment guide](../docs/deployment.md) and the [git workflow](../docs/git-workflow.md) show exactly when.

| File | Step | What to capture |
|---|---|---|
| `01-terraform-apply.png` | 1. Provision | End of `terraform apply` (*Apply complete*) and `terraform output` |
| `02-rds-instance.png` | 1. Provision | RDS console: *Available*, *Publicly accessible: No*, *Encryption: Enabled* |
| `03-web-before.png` | 2. Migrate and cut over | Web page: grey box, *Local MariaDB on the source host* |
| `04-session-manager.png` | 2. Migrate and cut over | Session Manager shell on the source host |
| `05-migrate.png` | 2. Migrate and cut over | `migrate-mariadb-to-rds.sh` steps 1–5 and *Done* |
| `06-verify.png` | 2. Migrate and cut over | `verify-migration.sh` table, every row `OK` |
| `07-web-after.png` | 2. Migrate and cut over | Web page: green box, *Amazon RDS for MySQL*, same data |
| `08-dashboard.png` | 3. Monitor | CloudWatch dashboard (with `generate-rds-load.sh` running, if you use it) |
| `09-slow-query-log.png` | 3. Monitor | Slow query log group with the `SLEEP(1.2)` queries (needs `generate-rds-load.sh`) |
| `10-alarm-email.png` | 3. Monitor | *ALARM* email from SNS (`set-alarm-state` test) |
| `11-smoke-test.png` | 3. Monitor (final check) | `tests/smoke-test.sh --data`, *All checks passed* |
| `12-branches.png` | Git workflow | Network graph: one branch per step, merged into `trunk` |
| `13-pull-requests.png` | Git workflow | Merged pull requests, one per step |

Take 01–11 before `terraform destroy`. Before sharing, crop or blur account IDs, endpoints and email addresses.
