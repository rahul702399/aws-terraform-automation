<div align="center">



\# ☁️ AWS Infrastructure Automation



\### Build cloud infrastructure from code, safely, automatically, and with no stored passwords



\*\*Terraform\*\* · \*\*GitHub Actions\*\* · \*\*AWS OIDC\*\* · \*\*Checkov\*\*



!\[Terraform](https://img.shields.io/badge/Terraform-Infrastructure\_as\_Code-7B42BC?logo=terraform\&logoColor=white)

!\[AWS](https://img.shields.io/badge/AWS-Cloud\_Infrastructure-FF9900?logo=amazonwebservices\&logoColor=white)

!\[GitHub Actions](https://img.shields.io/badge/GitHub\_Actions-CI%2FCD-2088FF?logo=githubactions\&logoColor=white)

!\[Linux](https://img.shields.io/badge/Amazon\_Linux-2023-FCC624?logo=linux\&logoColor=black)

!\[Checkov](https://img.shields.io/badge/Checkov-Policy\_Scanning-2E7D32)

!\[Region](https://img.shields.io/badge/Region-ap--south--1\_Mumbai-232F3E?logo=amazonaws\&logoColor=white)



</div>



\---



\## 📑 Table of Contents



\- \[What is this project?](#-what-is-this-project)

\- \[Highlights](#-highlights)

\- \[How it works](#-how-it-works-at-a-glance)

\- \[Architecture](#-architecture)

\- \[Keyless login with OIDC](#-keyless-login-with-oidc)

\- \[CI/CD pipeline](#-cicd-pipeline)

\- \[Project structure](#-project-structure)

\- \[Remote state](#-remote-state)

\- \[Security](#-security-and-policy-scanning)

\- \[Getting started](#-getting-started)

\- \[GitHub configuration](#-github-actions-configuration)

\- \[Screenshots](#-screenshots)

\- \[Challenges and lessons](#-challenges-and-lessons-learned)

\- \[Cost](#-cost-management)

\- \[Status and roadmap](#-project-status)

\- \[Author](#-author)



\---



\## 🌟 What is this project?



\*\*In one sentence:\*\* this project builds a small website server on Amazon Web Services (AWS) by running a written recipe, instead of clicking through the AWS console by hand.



Think of it like this:



| Everyday idea | In this project |

|---|---|

| 📖 A recipe | \*\*Terraform code\*\* describing what to build |

| 🧑‍🍳 A kitchen robot that follows recipes | \*\*Terraform\*\* itself |

| 👀 A taste-test before serving | \*\*Terraform plan\*\* and \*\*Checkov\*\* scan |

| ✅ The head chef saying "go ahead" | \*\*Manual approval\*\* in GitHub |

| 🔑 A temporary visitor pass instead of a master key | \*\*OIDC\*\* temporary credentials |



Every change is written as code, checked automatically, reviewed by a human, and only then built. Nothing is created by accident, and no permanent AWS passwords are stored anywhere.



\---



\## ✨ Highlights



| | Feature | What it means |

|---|---|---|

| 🧱 | \*\*Modular Terraform\*\* | Separate, reusable modules for network, security and server |

| 🔐 | \*\*No stored AWS keys\*\* | GitHub gets temporary credentials through OIDC |

| 🤖 | \*\*Automated checks\*\* | Formatting, validation, policy scan and plan on every push |

| 🛑 | \*\*Human approval\*\* | Deployment waits for a manual click on the `production` environment |

| 💾 | \*\*Safe remote state\*\* | State is kept in versioned, encrypted S3 with native locking |

| 🔍 | \*\*Policy scanning\*\* | Checkov reports security findings in the pipeline |

| 📈 | \*\*Network visibility\*\* | VPC Flow Logs are sent to CloudWatch |

| 🌍 | \*\*A live web server\*\* | Apache on Amazon Linux 2023 serving a page over HTTP |



\---



\## 🧭 How it works at a glance



```mermaid

flowchart LR

&#x20;   A\["✍️ Write Terraform code"] --> B\["⬆️ Push to GitHub"]

&#x20;   B --> C\["🤖 GitHub Actions<br/>runs checks"]

&#x20;   C --> D\["📋 Terraform plan<br/>shows what will change"]

&#x20;   D --> E{"🙋 Human<br/>approves?"}

&#x20;   E -- "Yes" --> F\["🚀 Terraform apply<br/>builds on AWS"]

&#x20;   E -- "No" --> G\["🛑 Nothing is built"]

&#x20;   F --> H\["🌍 Web server is live"]



&#x20;   style E fill:#fff3cd,stroke:#e0a800,color:#000

&#x20;   style F fill:#d4edda,stroke:#28a745,color:#000

&#x20;   style G fill:#f8d7da,stroke:#dc3545,color:#000

```



\---



\## 🏗️ Architecture



Everything runs in the \*\*Mumbai (`ap-south-1`)\*\* region, inside one private network (a VPC).



```mermaid

flowchart TB

&#x20;   DEV\["👩‍💻 Developer"] --> GH\["🐙 GitHub Repository"]

&#x20;   GH --> GHA\["⚙️ GitHub Actions"]



&#x20;   GHA -- "temporary credentials<br/>via OIDC" --> IAM\["🔑 AWS IAM Roles"]

&#x20;   GHA -- "reads and writes state" --> S3\[("🪣 S3 Remote State<br/>versioned + encrypted")]

&#x20;   GHA -- "terraform apply" --> VPC



&#x20;   subgraph AWS\["☁️ AWS Cloud · ap-south-1"]

&#x20;       subgraph VPC\["🌐 VPC · 10.20.0.0/16"]

&#x20;           IGW\["🚪 Internet Gateway"]



&#x20;           subgraph PUB\["Public subnets"]

&#x20;               PA\["Public Subnet A<br/>10.20.1.0/24"]

&#x20;               PB\["Public Subnet B<br/>10.20.2.0/24"]

&#x20;               EC2\["🖥️ EC2 t3.micro<br/>Apache web server"]

&#x20;           end



&#x20;           subgraph PRIV\["Private subnets · reserved for future use"]

&#x20;               PR1\["Private Subnet A<br/>10.20.11.0/24"]

&#x20;               PR2\["Private Subnet B<br/>10.20.12.0/24"]

&#x20;           end



&#x20;           SG\["🛡️ Security Group<br/>HTTP port 80 only"]

&#x20;           FL\["📈 VPC Flow Logs"]



&#x20;           IGW --> PA

&#x20;           IGW --> PB

&#x20;           PA --> EC2

&#x20;           SG -. "protects" .-> EC2

&#x20;       end

&#x20;       FL --> CW\["📊 CloudWatch Logs<br/>7-day retention"]

&#x20;   end



&#x20;   USER\["🌍 Internet user"] -- "HTTP" --> IGW



&#x20;   style EC2 fill:#fff3cd,stroke:#e0a800,color:#000

&#x20;   style S3 fill:#e7f1ff,stroke:#2088ff,color:#000

&#x20;   style SG fill:#d4edda,stroke:#28a745,color:#000

```



\### Network layout



| Resource | CIDR block | Type |

|---|---|---|

| VPC | `10.20.0.0/16` | Custom VPC |

| Public Subnet A | `10.20.1.0/24` | Public |

| Public Subnet B | `10.20.2.0/24` | Public |

| Private Subnet A | `10.20.11.0/24` | Private |

| Private Subnet B | `10.20.12.0/24` | Private |



The public subnets reach the internet through the Internet Gateway. The private subnets are reserved for future internal application and database workloads.



\### The web server



| Setting | Value |

|---|---|

| Instance type | `t3.micro` |

| Operating system | Amazon Linux 2023 |

| Web server | Apache HTTP Server, installed automatically with EC2 user data |

| Storage | 8 GB `gp3`, encrypted |

| Metadata service | IMDSv2 required |

| Inbound traffic | HTTP (port 80) only, with no SSH or RDP |

| Protection | Terraform `prevent\_destroy` lifecycle rule |



\---



\## 🔐 Keyless login with OIDC



Instead of saving AWS access keys in GitHub, the pipeline asks AWS for a \*\*temporary pass\*\* every time it runs.



```mermaid

sequenceDiagram

&#x20;   autonumber

&#x20;   participant GHA as ⚙️ GitHub Actions

&#x20;   participant OIDC as 🪪 GitHub OIDC Provider

&#x20;   participant STS as 🔑 AWS STS

&#x20;   participant AWS as ☁️ AWS Services



&#x20;   GHA->>OIDC: "I am repo rahul702399/aws-terraform-automation"

&#x20;   OIDC-->>GHA: Signed identity token

&#x20;   GHA->>STS: Present token, request role

&#x20;   Note over STS: Checks the token against<br/>the IAM role trust policy

&#x20;   STS-->>GHA: Temporary credentials (expire soon)

&#x20;   GHA->>AWS: Run Terraform with temporary credentials

```



\*\*Why this is better than access keys\*\*



\- 🚫 No long-lived secrets stored in GitHub

\- ⏱️ Credentials expire automatically

\- 🎯 Trust is limited to this repository (and the `production` environment for deployments)

\- 🔀 Separate IAM roles for \*\*planning\*\* and \*\*applying\*\*



\---



\## 🔁 CI/CD pipeline



```mermaid

flowchart TD

&#x20;   A\["Push or Pull Request"] --> B\["Checkout repository"]

&#x20;   B --> C\["Setup Terraform"]

&#x20;   C --> D\["Format check"]

&#x20;   D --> E\["Checkov scan"]

&#x20;   E --> F\["AWS login with OIDC"]

&#x20;   F --> G\["Terraform init<br/>S3 remote state"]

&#x20;   G --> H\["Terraform validate"]

&#x20;   H --> I\["Terraform plan"]

&#x20;   I --> J\["Manual workflow dispatch"]

&#x20;   J --> K{"Production<br/>approval"}

&#x20;   K -- "Approved" --> L\["Download saved plan"]

&#x20;   L --> M\["Terraform apply"]

&#x20;   K -- "Rejected" --> N\["Stop"]



&#x20;   style K fill:#fff3cd,stroke:#e0a800,color:#000

&#x20;   style M fill:#d4edda,stroke:#28a745,color:#000

&#x20;   style N fill:#f8d7da,stroke:#dc3545,color:#000

```



\### Stages



| Stage | What it does |

|---|---|

| Checkout | Fetches the repository code |

| Setup Terraform | Installs the configured Terraform version |

| Format check | Confirms the code follows Terraform formatting |

| Checkov scan | Reports infrastructure policy findings |

| AWS authentication | Assumes an IAM role using OIDC |

| Terraform init | Prepares providers and the S3 backend |

| Terraform validate | Checks the configuration is valid |

| Terraform plan | Shows exactly what would change |

| Manual approval | Waits for the `production` environment approval |

| Terraform apply | Applies the saved plan when explicitly enabled |



\### Triggers



| Trigger | What runs |

|---|---|

| Push to `main` | Validation, scanning and planning |

| Pull request | Formatting, scanning and validation |

| Manual dispatch | Planning and the gated deployment workflow |



The apply job is restricted to the `main` branch and needs approval through the GitHub `production` environment. A \*\*safe mode\*\* lets you test the apply workflow without changing any infrastructure.



\---



\## 📂 Project structure



```text

aws-terraform-automation/

│

├── .github/

│   └── workflows/           # GitHub Actions pipeline

│

├── modules/

│   ├── vpc/                 # VPC, subnets, gateway, routes, flow logs

│   ├── security/            # Security group

│   └── ec2/                 # Apache web server instance

│

├── environments/            # Environment-specific configuration

├── docs/                    # Documentation

├── screenshots/             # Project screenshots

├── scripts/                 # Helper scripts

│

├── main.tf                  # Calls the modules

├── variables.tf             # Input variables

├── outputs.tf               # Output values

├── providers.tf             # AWS provider and S3 backend

├── .terraform.lock.hcl      # Provider version lock

├── .gitignore

└── README.md

```



\### What each module does



| Module | Responsibilities |

|---|---|

| 🌐 \*\*vpc\*\* | VPC, public and private subnets, Internet Gateway, route tables and associations, VPC Flow Logs, CloudWatch log group, Flow Logs IAM role and policy |

| 🛡️ \*\*security\*\* | Security group, inbound HTTP rule, outbound connectivity |

| 🖥️ \*\*ec2\*\* | Instance, Apache installation through user data, encrypted EBS storage, metadata options, tags, lifecycle protection |



\---



\## 💾 Remote state



Terraform's \*\*state file\*\* is its memory of what it has built. Here it is kept in Amazon S3 instead of on a laptop, so the pipeline and the developer always see the same truth.



\- ✅ Centralised storage

\- 🔒 Server-side encryption

\- 🕰️ Bucket versioning, so older states can be recovered

\- 🚧 Native S3 state locking, so two runs cannot write at once

\- 🔗 Shared with GitHub Actions through the S3 backend



```hcl

terraform {

&#x20; backend "s3" {

&#x20;   bucket       = "<YOUR-STATE-BUCKET>"

&#x20;   key          = "aws-terraform-automation/terraform.tfstate"

&#x20;   region       = "ap-south-1"

&#x20;   encrypt      = true

&#x20;   use\_lockfile = true

&#x20; }

}

```



> ⚠️ State files and saved plans can contain sensitive data. They are listed in `.gitignore` and must never be committed.



\---



\## 🛡️ Security and policy scanning



\*\*Checkov\*\* scans the Terraform code on every run. It currently runs in \*\*reporting mode\*\* (`soft\_fail: true`), so findings are shown but do not block the pipeline.



\### Controls in place



| Control | Status |

|---|---|

| Encrypted EC2 root volume | ✅ |

| IMDSv2 required | ✅ |

| No inbound SSH or RDP | ✅ |

| VPC Flow Logs enabled | ✅ |

| Dedicated log delivery role | ✅ |

| Encrypted remote state | ✅ |

| OIDC instead of access keys | ✅ |

| Manual production approval | ✅ |



\### Known limitations



This is a \*\*learning and demonstration environment\*\*, not a production-hardened deployment. The public HTTP endpoint, public EC2 address, broad outbound access, seven-day log retention and some Checkov findings are documented trade-offs.



A production version would add HTTPS, private application hosting, tighter IAM permissions, longer log retention and enforced policy checks.



\---



\## 🚀 Getting started



\### Prerequisites



\- An AWS account and the AWS CLI

\- Terraform

\- Git and a GitHub account

\- AWS permissions to provision infrastructure

\- An S3 bucket for remote state



\### Steps



\*\*1. Clone the repository\*\*



```bash

git clone https://github.com/rahul702399/aws-terraform-automation.git

cd aws-terraform-automation

```



\*\*2. Initialise Terraform\*\*



```bash

terraform init

```



\*\*3. Format and validate\*\*



```bash

terraform fmt -recursive

terraform validate

```



\*\*4. Preview the changes\*\*



```bash

terraform plan

```



\*\*5. Deploy\*\* (review the plan first)



```bash

terraform apply

```



Type `yes` when prompted.



\*\*6. Verify\*\*



```bash

terraform state list

terraform plan

```



Expected result:



```text

No changes. Your infrastructure matches the configuration.

```



\---



\## ⚙️ GitHub Actions configuration



Set these variables before running the workflow:



| Variable | Where | Purpose |

|---|---|---|

| `AWS\_ROLE\_ARN` | Repository variables | Role used for Terraform planning |

| `AWS\_APPLY\_ROLE\_ARN` | `production` environment variables | Role used for Terraform deployment |



Also create a GitHub environment named \*\*`production`\*\* and add the required reviewers. The AWS OIDC provider and both IAM roles must exist before the workflow runs.



\---



\## 📸 Screenshots



Add your screenshots to the `screenshots/` folder using the file names below, and they will appear here.



| Architecture | GitHub Actions |

|:---:|:---:|

| !\[Architecture](screenshots/architecture.png) | !\[GitHub Actions](screenshots/github-actions.png) |

| \*Overall AWS design\* | \*Successful CI/CD run\* |



| Terraform Plan | AWS VPC |

|:---:|:---:|

| !\[Terraform Plan](screenshots/terraform-plan.png) | !\[AWS VPC](screenshots/aws-vpc.png) |

| \*Infrastructure in sync\* | \*Custom VPC and subnets\* |



| EC2 Instance | Web Application |

|:---:|:---:|

| !\[EC2 Instance](screenshots/ec2-instance.png) | !\[Web Application](screenshots/web-app.png) |

| \*Apache server running\* | \*Page served over HTTP\* |



| CloudWatch Flow Logs | Production Approval |

|:---:|:---:|

| !\[CloudWatch](screenshots/cloudwatch-flow-logs.png) | !\[Production Approval](screenshots/production-approval.png) |

| \*Network traffic logs\* | \*Manual deployment gate\* |



\---



\## 🏁 Results



\- ✅ Modular AWS infrastructure provisioned with Terraform

\- ✅ Apache web server deployed on EC2

\- ✅ S3 remote state with native locking

\- ✅ GitHub Actions authenticated to AWS through OIDC

\- ✅ Production approval workflow in place

\- ✅ Checkov policy scanning integrated

\- ✅ VPC Flow Logs delivered to CloudWatch

\- ✅ Infrastructure verified in sync with the code



```text

Success! The configuration is valid.

```



```text

No changes. Your infrastructure matches the configuration.

```



The infrastructure was deployed locally with Terraform. The GitHub Actions approval and apply workflow was tested in \*\*safe mode\*\*, without applying additional changes.



\---



\## 🧗 Challenges and lessons learned



\### 🔑 The OIDC subject mismatch



\*\*Problem:\*\* GitHub Actions failed with `Not authorized to perform sts:AssumeRoleWithWebIdentity`, even though the provider, role, audience and branch were all correct.



\*\*Cause:\*\* GitHub now issues the token subject in a newer \*\*immutable format\*\* that includes the numeric owner and repository IDs, for example `repo:owner@ID/repo@ID:ref:refs/heads/main`. The IAM trust policy still expected the older name-only format.



\*\*Fix:\*\* The trust policy was updated to the exact subject GitHub reported, still restricted to this one repository and branch, with no wildcards.



\### Other lessons



| Challenge | What it taught |

|---|---|

| Plan failed with a 403 | A role that can log in still needs permissions to read AWS resources |

| Existing local state | Migrating state into S3 safely before running the pipeline |

| Risk of EC2 replacement | Pinning behaviour so a newer AMI does not rebuild a running server |

| Splitting code into modules | Using `moved` blocks so resources are renamed in state, not recreated |

| Reading Checkov findings | Telling real risks apart from accepted demo trade-offs |



\*\*Skills practised:\*\* Infrastructure as Code · AWS networking and compute · Terraform state management · GitHub Actions CI/CD · IAM and OIDC · policy scanning · CloudWatch logging · change management



\---



\## 💰 Cost management



Resources can incur charges while deployed, including \*\*EC2, EBS, public IPv4 addresses, S3 and CloudWatch Logs\*\*. Review the plan and current AWS pricing before deploying.



\- The EC2 instance has `prevent\_destroy` protection. To tear it down intentionally, review and remove that protection first.

\- The S3 state bucket and any stored object versions need separate cleanup when no longer required.

\- Stopping the EC2 instance from the console is a reversible way to pause its compute charges.



\---



\## 📊 Project status



| Component | Status |

|---|---|

| Terraform modules | ✅ Implemented |

| AWS VPC with public and private subnets | ✅ Implemented |

| EC2 Apache server | ✅ Deployed |

| S3 remote state and locking | ✅ Configured |

| GitHub Actions | ✅ Implemented |

| AWS OIDC | ✅ Tested |

| Production approval | 🧪 Tested in safe mode |

| Checkov | 📋 Reporting mode |

| VPC Flow Logs | ✅ Deployed |

| Terraform synchronisation | ✅ Verified |



\## 🔮 Roadmap



\- \[ ] HTTPS-enabled hosting

\- \[ ] Application Load Balancer

\- \[ ] Private EC2 application deployment

\- \[ ] Auto Scaling Groups

\- \[ ] Monitoring dashboards

\- \[ ] Environment-specific Terraform configurations

\- \[ ] Additional automated tests

\- \[ ] Enforced (blocking) policy checks



\---



\## 👤 Author



<div align="center">



\*\*Rahul Saini\*\*



Cloud \& DevOps Engineer · B.Tech Computer Science Engineering



\[!\[GitHub](https://img.shields.io/badge/GitHub-rahul702399-181717?logo=github\&logoColor=white)](https://github.com/rahul702399)

\[!\[LinkedIn](https://img.shields.io/badge/LinkedIn-Rahul\_Saini-0A66C2?logo=linkedin\&logoColor=white)](https://www.linkedin.com/in/rahul-saini-91ba0a339/)

\[!\[Portfolio](https://img.shields.io/badge/Portfolio-rahulsaini1.netlify.app-FF5722?logo=netlify\&logoColor=white)](https://rahulsaini1.netlify.app/)



</div>



\---



<div align="center">



Built as a hands-on DevOps project to demonstrate practical experience with Terraform, AWS, GitHub Actions and Infrastructure as Code.



⭐ If you found this project useful, consider giving it a star.



</div>

