# Terraform AWS Elastic Beanstalk Project

This project provisions a complete AWS application stack with Terraform and deploys a Flask application on Elastic Beanstalk. The current implementation uses a custom VPC, public and private subnets, a public application load balancer, private Elastic Beanstalk instances, a private RDS MySQL database, a private admin EC2 instance managed through SSM, security groups, S3-based app artifacts, and AWS Secrets Manager-backed database credentials.

## Live Deployment

- Environment: `internship-flask-env`
- Status: `Ready`
- Health: `Green / Ok`
Verified responses:

- `/` returns `Connected to RDS successfully!`
- `/health` returns `{"status":"ok"}`

## Project Goal

The goal of this project is to demonstrate an end-to-end AWS deployment using Infrastructure as Code. Instead of building resources manually in the AWS console, the stack is defined in Terraform and the application is packaged and deployed through Elastic Beanstalk in a repeatable way.

This project is useful for:

- learning Terraform module design
- practicing AWS networking and security fundamentals
- understanding Elastic Beanstalk deployment behavior
- connecting a Flask app to a managed RDS database
- building a portfolio-ready DevOps or cloud project

## Architecture Overview

The deployed stack contains these major layers:

- **Networking layer**
  A custom VPC with two public subnets and two private subnets across two availability zones in `us-east-1`.

- **Ingress layer**
  A public Application Load Balancer created and managed by Elastic Beanstalk receives HTTP traffic from the internet.

- **Application layer**
  Elastic Beanstalk EC2 instances run in private subnets and host the Flask app with Gunicorn and Nginx.

- **Data layer**
  Amazon RDS MySQL runs in private subnets and accepts database traffic only from trusted security groups.

- **Secrets layer**
  RDS manages the master password in AWS Secrets Manager. The Flask app reads the secret at runtime using the Beanstalk EC2 instance profile.

- **Operations layer**
  A private admin EC2 instance exists for controlled admin access and is managed with AWS Systems Manager Session Manager instead of public SSH.

- **Artifact layer**
  Terraform packages the app into `sample-app.zip`, uploads it to S3, and creates a Beanstalk application version from that artifact.

## Architecture Diagram

```mermaid
flowchart LR
    user([Internet User]) --> cname[Elastic Beanstalk CNAME]
    tf[Terraform] --> s3[(S3 App Artifact Bucket)]
    tf --> sm[(Secrets Manager)]

    subgraph aws[AWS us-east-1]
        subgraph vpc[Custom VPC]
            subgraph public[Public Subnets]
                alb[Application Load Balancer]
                nat[NAT Gateway]
            end

            subgraph private[Private Subnets]
                eb[Elastic Beanstalk EC2]
                app[Flask App<br/>Gunicorn + Nginx]
                rds[(Amazon RDS MySQL)]
                admin[Admin EC2<br/>SSM Managed]
            end
        end
    end

    cname --> alb
    alb --> eb
    eb --> app
    app --> rds
    app --> sm
    s3 --> eb
    eb --> nat
    admin -. Session Manager .-> nat
    admin -. MySQL 3306 .-> rds

    classDef edge fill:#E8F1FF,stroke:#2563EB,color:#0F172A,stroke-width:1.4px;
    classDef infra fill:#F8FAFC,stroke:#64748B,color:#0F172A,stroke-width:1.1px;
    classDef appTier fill:#DCFCE7,stroke:#16A34A,color:#14532D,stroke-width:1.4px;
    classDef dataTier fill:#FEF3C7,stroke:#D97706,color:#78350F,stroke-width:1.4px;
    classDef ops fill:#F3E8FF,stroke:#7C3AED,color:#4C1D95,stroke-width:1.4px;

    class user,cname edge;
    class tf,s3,sm,alb,nat infra;
    class eb,app appTier;
    class rds dataTier;
    class admin ops;
```

Fallback text view:

```text
Internet User
    |
    v
Elastic Beanstalk CNAME
    |
    v
Public Application Load Balancer
    |
    v
Elastic Beanstalk EC2 (Private Subnets)
    |
    v
Flask App (Gunicorn + Nginx)
    | \
    |  \--> Secrets Manager
    |
    v
Amazon RDS MySQL

Terraform --> S3 App Artifact Bucket --> Elastic Beanstalk
Private Admin EC2 --> Session Manager / AWS APIs
Private Admin EC2 --> RDS
Elastic Beanstalk --> NAT Gateway --> outbound AWS/service access
```

## Traffic Flow

### Inbound request flow

1. A user opens the Elastic Beanstalk environment URL.
2. DNS resolves the Elastic Beanstalk CNAME.
3. Traffic reaches the public Application Load Balancer.
4. The ALB forwards traffic to Elastic Beanstalk EC2 instances in private subnets.
5. Nginx and Gunicorn serve the Flask application.

### Application-to-database flow

1. The app reads `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_ENGINE`, and `DB_SECRET_ARN` from Elastic Beanstalk environment variables.
2. The app uses its IAM role to read the database credentials from Secrets Manager.
3. The app opens a MySQL connection to the RDS private endpoint.
4. The RDS security group allows port `3306` only from the Beanstalk app security group and the admin EC2 security group.

### Health check flow

1. Elastic Beanstalk checks `/health`.
2. The Flask app returns HTTP `200` with a lightweight JSON response.
3. Enhanced health stays green as long as the app instances are alive and Beanstalk can collect telemetry.

## Repository Structure

```text
terraform-aws-beanstalk-project/
├── app/
│   ├── app.py
│   ├── Procfile
│   └── requirements.txt
├── modules/
│   ├── beanstalk/
│   ├── ec2/
│   ├── rds/
│   ├── security_groups/
│   └── vpc/
├── scripts/
│   ├── check_db_connection.ps1
│   └── deploy_app.ps1
├── .gitignore
├── deploy.ps1
├── main.tf
├── outputs.tf
├── provider.tf
├── README.md
├── sample-app.zip
├── terraform.tfvars
├── terraform.tfvars.example
├── variables.tf
└── versions.tf
```

## Terraform Modules

### `modules/vpc`

Creates:

- one VPC
- two public subnets
- two private subnets
- one internet gateway
- one NAT gateway
- one public route table
- one private route table
- subnet route associations

Design intent:

- public subnets host the ALB and NAT gateway
- private subnets host the Beanstalk instances, RDS, and admin EC2

### `modules/security_groups`

Creates four security groups:

- **ALB security group**
  Allows inbound HTTP `80` from the internet.

- **Beanstalk app security group**
  Allows inbound HTTP `80` only from the ALB security group.

- **Admin EC2 security group**
  Used by the private admin instance. It does not expose public SSH.

- **RDS security group**
  Allows inbound MySQL `3306` only from the Beanstalk app security group and the admin EC2 security group.

### `modules/rds`

Creates:

- an RDS subnet group
- a MySQL RDS instance

Important characteristics:

- engine: MySQL
- private only
- storage encrypted
- deletion protection enabled
- final snapshot required on destroy
- RDS-managed Secrets Manager password
- backup retention configured through Terraform

### `modules/ec2`

Creates a private admin EC2 instance with an IAM role that allows Systems Manager Session Manager access. This removes the need for opening SSH to the internet.

### `modules/beanstalk`

Creates:

- Elastic Beanstalk application
- Elastic Beanstalk application version
- Elastic Beanstalk environment
- IAM role for Beanstalk EC2 instances
- IAM instance profile for Beanstalk EC2 instances
- scoped Secrets Manager read policy for the RDS secret

Important implementation details:

- Beanstalk runs in private subnets
- the load balancer runs in public subnets
- the environment uses `/health` for health checks
- CloudWatch log streaming is enabled
- rolling deployments are enabled
- application versions are derived from the app zip hash
- the app gets endpoint values from environment variables and credentials from Secrets Manager

## Application Behavior

The Flask application exposes two routes:

- `/`
  Connects to RDS and runs `SELECT 1`.

- `/health`
  Returns a lightweight HTTP `200` response for Beanstalk health checks.

The application uses:

- `Flask`
- `gunicorn`
- `PyMySQL`
- `boto3`
- `cryptography`

`cryptography` is required for newer MySQL authentication behavior, and `boto3` is used to read credentials from Secrets Manager at runtime.

## Security Design Decisions

### 1. Keep the database private

The RDS instance is deployed in private subnets and is not publicly accessible.

Why it matters:

- internet users cannot connect directly to the database
- the data tier is isolated from the public edge
- access is limited to trusted resources inside the VPC

### 2. Put the app tier in private subnets

The Beanstalk EC2 instances are private, while only the ALB is public.

Why it matters:

- the application hosts are not directly reachable from the internet
- the public entry point is reduced to the load balancer
- this is much closer to a real production layout

### 3. Use IAM plus Secrets Manager instead of plaintext passwords

The database password is not stored in `terraform.tfvars`. RDS manages the master password in Secrets Manager, and the app reads it by using its instance profile.

Why it matters:

- no plaintext password is required in the Terraform variables file
- credentials are not injected into Beanstalk as raw environment variables
- secret access is auditable and policy-controlled

### 4. Use security groups for least-necessary traffic paths

RDS only allows port `3306` from the Beanstalk app tier and the admin EC2 security group.

Why it matters:

- the database is not exposed to the internet
- access paths are explicit and narrow
- the network trust boundary is easier to reason about

### 5. Use Session Manager instead of public SSH

The admin EC2 instance is private and managed through SSM.

Why it matters:

- no public port `22` is required
- there is no key-pair handling burden for basic access
- access is logged and IAM-controlled

### 6. Separate liveness from dependency health

The `/health` endpoint does not depend on the database.

Why it matters:

- Beanstalk can judge whether the web tier is alive independently of RDS
- deployments are more stable
- debugging is easier when liveness and dependency readiness are separated

### 7. Use immutable application versioning

The Beanstalk application version label is derived from the zip hash.

Why it matters:

- each deployment maps to a unique artifact
- updates are predictable and repeatable
- rollback and troubleshooting are easier

## Deployment Workflow

1. Terraform packages the app into `sample-app.zip`.
2. Terraform uploads the artifact to S3.
3. Terraform creates the VPC, security groups, NAT gateway, private RDS instance, private admin EC2 instance, and Elastic Beanstalk environment.
4. RDS creates and manages the database password in Secrets Manager.
5. Terraform creates a Beanstalk application version from the S3 artifact.
6. Elastic Beanstalk deploys the application to EC2 instances in private subnets.
7. The application reads the DB secret at runtime and connects to the private RDS endpoint.
8. The ALB serves traffic from the public CNAME, and Beanstalk health becomes green when `/health` returns `200`.

## Prerequisites

Before deploying, make sure you have:

- an AWS account
- AWS CLI installed and configured
- Terraform installed
- permissions to create VPC, EC2, IAM, RDS, S3, Secrets Manager, and Elastic Beanstalk resources

Helpful local tools:

- PowerShell
- `terraform`
- `aws`

## Example Variables

Current `terraform.tfvars` values are similar to:

```hcl
region                     = "us-east-1"
project_name               = "internship-beanstalk"
environment                = "dev"
beanstalk_app_name         = "internship-flask-app"
beanstalk_env_name         = "internship-flask-env"
db_engine                  = "mysql"
db_name                    = "appdb"
db_username                = "appadmin"
db_backup_retention_period = 1
app_min_size               = 2
app_max_size               = 4
db_multi_az                = false
db_deletion_protection     = true
```

The database password is not defined here because RDS manages it in Secrets Manager.

## How to Deploy

### 1. Check AWS access

```powershell
aws sts get-caller-identity
```

### 2. Initialize Terraform

```powershell
terraform init -upgrade
```

### 3. Format and validate

```powershell
terraform fmt -recursive
terraform validate
```

### 4. Review the plan

```powershell
terraform plan -no-color
```

### 5. Apply the stack

```powershell
terraform apply -auto-approve -no-color
```

### 6. Read outputs

```powershell
terraform output
```

### 7. Optional app-only redeploy

```powershell
powershell -File .\scripts\deploy_app.ps1
```

## Validation Steps

### Check Terraform outputs

```powershell
terraform output application_url
terraform output health_url
terraform output rds_endpoint
terraform output admin_ssm_start_session_command
```

### Check the live application

```powershell
Invoke-WebRequest -Uri "http://internship-flask-env.eba-f8ytqfy7.us-east-1.elasticbeanstalk.com/"
```

Expected result:

`Connected to RDS successfully!`

### Check the health endpoint

```powershell
Invoke-WebRequest -Uri "http://internship-flask-env.eba-f8ytqfy7.us-east-1.elasticbeanstalk.com/health"
```

Expected result:

`{"status":"ok"}`

### Check Beanstalk health

```powershell
aws elasticbeanstalk describe-environment-health `
  --environment-name internship-flask-env `
  --attribute-names All `
  --region us-east-1
```

Expected final state:

- `Status: Ready`
- `HealthStatus: Ok`
- `Color: Green`

### Start an admin SSM session

```powershell
aws ssm start-session --target i-03744cc96e564a993
```

### Run the DB verification helper

```powershell
powershell -File .\scripts\check_db_connection.ps1
```

## Useful Outputs

The project exposes these useful outputs:

- `application_url`
- `health_url`
- `beanstalk_application_name`
- `beanstalk_environment_name`
- `public_subnets`
- `private_subnets`
- `rds_endpoint`
- `rds_secret_arn`
- `admin_instance_id`
- `admin_ssm_start_session_command`

## Troubleshooting

### Issue: Beanstalk health is grey or has no data

Possible cause:

- the Beanstalk EC2 instance profile is missing required policies

What this project does:

- creates a Beanstalk instance role in Terraform
- attaches the standard Beanstalk managed policies
- enables health and log streaming support

### Issue: App returns 500 even though the environment is green

Possible causes:

- the app is alive, but DB configuration is wrong
- the DB host is passed incorrectly
- the secret format assumed by the app does not match the actual AWS secret
- MySQL authentication needs `cryptography`

What this project does:

- passes `DB_HOST` and `DB_PORT` separately
- reads credentials from Secrets Manager
- combines secret credentials with endpoint values from environment variables
- includes `cryptography` in `requirements.txt`

### Issue: Terraform apply fails on RDS backup settings

Possible cause:

- free tier constraints can reject higher backup retention values

What was used here:

- `db_backup_retention_period = 1`

### Issue: New app code does not deploy

Possible cause:

- the application version label did not change

What this project does:

- derives the version label from the app zip hash so each bundle creates a new Beanstalk application version

## Lessons Learned

### Beanstalk health and app behavior are different signals

The environment can be green while the homepage still fails. In this project, `/health` succeeded before the root route did because the application was alive but the DB secret parsing was wrong.

Key lesson:

- always verify both platform health and real application behavior

### Managed secrets do not always have the shape your app expects

The RDS-managed Secrets Manager secret stored only the username and password. The app initially expected `host` inside the secret and failed until it was updated to merge secret credentials with `DB_HOST` and `DB_PORT` from the environment.

Key lesson:

- inspect the real managed secret payload before hardcoding assumptions in application logic

### Private tiers improve security but require cleaner wiring

Moving the app tier into private subnets made the design much safer, but it also meant NAT, routing, IAM, and runtime configuration had to be aligned properly.

Key lesson:

- production-style security boundaries are good, but they force better infrastructure discipline

### Immutable app versioning reduces deployment confusion

Hash-based version labels made redeployments predictable and removed ambiguity about what artifact was actually running.

Key lesson:

- treat deployment bundles as immutable artifacts

### Observability belongs in the design

Health checks, environment events, logs, and explicit Terraform outputs made debugging much faster.

Key lesson:

- build for troubleshooting from the start, not after the first incident

## Remaining Improvements

This stack is much stronger now, but these would be the next production upgrades:

1. Move Terraform state to a remote S3 backend with locking.
2. Add HTTPS with ACM and optionally Route 53.
3. Add CloudWatch alarms and dashboards.
4. Replace the single NAT gateway with a more resilient multi-AZ strategy or VPC endpoints where appropriate.
5. Add CI/CD with GitHub Actions, CodePipeline, or another deployment workflow.
6. Consider removing the admin EC2 instance entirely if Session Manager access is not needed.
7. Add WAF or stronger edge protections in front of the ALB.

## Cleanup

To destroy the stack:

```powershell
terraform destroy -auto-approve
```

Be careful:

- this removes the VPC, ALB, Beanstalk environment, EC2 instances, RDS instance, NAT gateway, and S3 bucket
- RDS deletion protection must be handled before destroy if it remains enabled
- the DB is configured to require a final snapshot on deletion

## Final Status

Latest verified status on April 27, 2026:

- Elastic Beanstalk environment: `internship-flask-env`
- Elastic Beanstalk status: `Ready`
- Elastic Beanstalk health: `Green / Ok`
- App root route: `200 OK`
- Health route: `200 OK`
- Live URL: `http://internship-flask-env.eba-f8ytqfy7.us-east-1.elasticbeanstalk.com`

The production-oriented Terraform refactor in this repository is now applied and working end to end.
