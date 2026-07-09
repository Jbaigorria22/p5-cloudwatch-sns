# P5 — CloudWatch + SNS Monitoring

> AWS SAA-C03 portfolio project — CloudWatch monitoring and alerting built with Terraform, following an ephemeral infrastructure methodology: build, learn, destroy.

## Architecture Overview

```
[EC2 t2.micro] ──CPUUtilization──▶ [CloudWatch Alarm] ──ALARM / OK──▶ [SNS Topic] ──email──▶ [Subscriber]
      │                                    │
      └──────────────metric────────────────┴──────────▶ [CloudWatch Dashboard]

Access to the instance: AWS Systems Manager Session Manager
(no SSH, no key pairs, no port 22 exposed)
```

| Resource | Detail |
|---|---|
| EC2 | t2.micro, Amazon Linux 2 (latest AMI via data source), default VPC |
| CloudWatch Alarm | `CPUUtilization` ≥ 70%, 2 datapoints within 4 minutes (period 120s) |
| SNS Topic | Email subscription, notifies on both `ALARM` and `OK` |
| CloudWatch Dashboard | Widget with the instance's CPU metric |
| IAM Role + Instance Profile | `AmazonSSMManagedInstanceCore` — enables Session Manager access |

**Key design principle:** the instance has no SSH access path at all. Management is done exclusively through Session Manager, using temporary, IAM-controlled credentials instead of a key pair.

## Deploy with Terraform

```bash
# Configure
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set your real alert_email

# Deploy
terraform init
terraform plan
terraform apply
```

After `apply`, AWS sends a confirmation email to `alert_email`. **The subscription must be confirmed before any alarm notification will actually arrive.**

## Key Outputs

```
sns_topic_arn   → ARN of the SNS Topic used for alerts
instance_id     → ID of the monitored EC2 instance
dashboard_url   → Direct link to the CloudWatch Dashboard in the AWS console
```

## Issues Encountered & Solutions

**1. Capacity error on instance launch**
`terraform apply` failed with:
```
Your requested instance type (t2.micro) is not supported in your requested
Availability Zone (sa-east-1b). Please retry your request by not specifying
an Availability Zone or choosing sa-east-1a, sa-east-1c.
```
The `aws_subnets` data source was pulling every subnet in the default VPC, and Terraform picked one in `sa-east-1b` — an AZ where `t2.micro` isn't offered in this account. **Fix:** added an explicit `availability-zone` filter to the data source, restricting it to `sa-east-1a` and `sa-east-1c` only, so the instance always lands on a supported AZ.

**2. Secure access without SSH**
The instance needed to be reachable for troubleshooting, but opening port 22 (even scoped to a single IP) was more exposure than the project's threat model called for. **Fix:** attached an IAM Role with the `AmazonSSMManagedInstanceCore` managed policy via an Instance Profile, enabling AWS Systems Manager Session Manager. Access now goes through IAM-authenticated, logged sessions in the AWS console/CLI — no open inbound port, no key pair to lose or rotate.

## AWS SAA-C03 Concepts Applied

| Concept | What this project demonstrates |
|---|---|
| **Basic vs. Detailed Monitoring** | Default EC2 monitoring reports metrics every 5 minutes; Detailed Monitoring drops that to 1 minute — a factor to weigh against the alarm's 120s period when tuning alert responsiveness |
| **Evaluation periods & datapoints to alarm** | The alarm requires 2 out of 2 datapoints of 120s over threshold before transitioning to `ALARM`, avoiding false positives from a single CPU spike |
| **SNS pub/sub pattern** | A single topic decouples the alarm (publisher) from the notification channel (email subscriber) — more subscribers or protocols (SMS, Lambda, SQS) could be added without touching the alarm |
| **Session Manager over SSH** | AWS-recommended practice: no inbound port, no key pair management, and every session is IAM-authenticated and auditable via CloudTrail |

## Destroy

```bash
terraform destroy
```

This is ephemeral infrastructure — built to validate the concept, then torn down to avoid unnecessary cost.

---
*Built as part of ongoing AWS SAA-C03 exam prep.*
