# Capstone Project: Event-Driven Auto-Remediation and Observability System on AWS

## Overview

This project builds a complete event-driven DevOps solution on AWS that automatically detects configuration drift, streams operational events, remediates non-compliant resources, and provides full observability through monitoring and tracing.

---

## Architecture

```
AWS Config (detects non-compliant security group)
        │
        ▼
Amazon EventBridge (ConfigNonCompliantRule)
        │
   ┌────┴────────────────┐
   │         │           │
   ▼         ▼           ▼
Amazon SQS  Kinesis   Step Functions
(audit)   (streaming) (orchestration)
                          │
                     ┌────┴────┐
                     ▼         ▼
                  Lambda     SSM
               (evaluate)  (remediate)
                     │
                     ▼
            CloudWatch + X-Ray
           (logs, metrics, traces)
```

---

## AWS Services Used

| Service | Purpose |
|---------|---------|
| AWS Config | Detects non-compliant security groups (open SSH) |
| Amazon EventBridge | Captures Config events and fans out to targets |
| Amazon SQS | Audit trail queue for all compliance events |
| Amazon Kinesis | Real-time streaming of operational events |
| AWS Step Functions | Orchestrates the evaluation and remediation workflow |
| AWS Lambda | Evaluates non-compliant resources |
| AWS Systems Manager | Automates remediation of security group rules |
| Amazon CloudWatch | Logs, metrics, and alarms |
| AWS X-Ray | Distributed tracing for Lambda |
| Amazon SNS | Alert notifications |

---

## Project Structure

```
capstone-auto-remediation/
├── README.md
├── lambda/
│   └── lambda.py
├── stepfunctions/
│   └── state-machine.json
├── scripts/
│   └── capstone-cli-scripts.sh
└── screenshots/
    ├── config-recorder.png
    ├── config-rule.png
    ├── config-noncompliant.png
    ├── stepfunctions-execution.png
    ├── cloudwatch-logs.png
    └── security-group-port22.png
```

---


---

## Screenshots

### AWS Config Rule
![AWS Config Rule](screenshots/AWS%20Config%20rule.png)

### CloudWatch Lambda Logs
![CloudWatch Lambda Logs](screenshots/CloudWatch%20Lambda%20Logs.png)

### Config Non-Compliant
![Config Non-Compliant](screenshots/Config%20-noncompliant.png)

### Config Recorder
![Config Recorder](screenshots/Config%20Recorder.png)

### Restricted SSH
![Restricted SSH](screenshots/restricted%20ssh.png)

### Security Group with Port 22 Open
![Security Group with Port 22 Open](screenshots/Security%20Group%20with%20port%2022%20open.png)

### Step Functions Execution
![Step Functions Execution](screenshots/Step%20Functions%20Execution.png)


| Screenshot | Description |
|------------|-------------|
| `config-recorder.png` | AWS Config recorder showing **Recording is on** |
| `config-rule.png` | `restricted-ssh` rule active with `INCOMING_SSH_DISABLED` |
| `config-noncompliant.png` | Security group marked **Noncompliant** in Config |
| `stepfunctions-execution.png` | Step Functions showing **Succeeded** execution |
| `cloudwatch-logs.png` | Lambda logs showing `NON_COMPLIANT` event |
| `security-group-port22.png` | Security group with port 22 open to `0.0.0.0/0` |

