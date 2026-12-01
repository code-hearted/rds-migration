# Cost estimation

**Free Tier cost (November 2026): $0.** The defaults stay within the AWS Free Tier. Without Free Tier allowances or credits, the build costs the figures below.

## Free Tier settings

| Resource | Setting | Why |
|---|---|---|
| RDS instance | `db.t4g.micro`, Single-AZ | Smallest class; Free Tier eligible |
| RDS storage | 20 GiB gp3, autoscaling off | Matches the 20 GiB allowance, can't grow past it |
| RDS backups | 1 day | Within the backup allowance |
| EC2 instance | `t3.micro` | Free Tier eligible (check your region with the command below) |
| EBS volume | 8 GiB gp3 | Well within the 30 GiB allowance |
| Enhanced Monitoring | off | Avoids extra CloudWatch Logs usage |
| Multi-AZ, NAT gateway | not used | Not covered by the Free Tier |
| CloudWatch | 4 alarms, 1 dashboard | Within the free tier: 10 alarms and 3 dashboards (up to 50 metrics each) |
| Parameter Store, SNS email | standard parameters, email only | Free |

Check which EC2 types are Free Tier eligible in your region ([AWS docs](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-free-tier-usage.html)):

```bash
aws ec2 describe-instance-types --region eu-west-2 \
  --filters Name=free-tier-eligible,Values=true --query "InstanceTypes[*].[InstanceType]" --output text | sort
```

## Outside the Free Tier ([AWS Pricing Calculator](https://calculator.aws/#/estimate?id=31a0c6f852a9b6b90981f650a555aac75e0573f5), eu-west-2, November 2026)

| Item | Monthly |
|---|---|
| RDS `db.t4g.micro`, MySQL, Single-AZ, 20 GiB gp3 | $15.80 |
| EC2 `t3.micro` with 8 GiB gp3 EBS, On-Demand | $9.35 |
| Public IPv4 address | $3.65 |
| **Total** | **$28.80** (about $0.04 an hour) |

Prices change; check them with the steps below.
  

## Staying free  

- One session at a time, then `terraform destroy`: allowances are monthly and cover your whole account.
- Leave `db_multi_az` off, `db_allocated_storage` at 20 and the instance classes small.
- Set an AWS Budget (for example $1) for an email before anything is charged.