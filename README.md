# AWS Infrastructure Automation with Terraform and Jenkins

Provisioning an AWS web server with Terraform and automating infrastructure deployment using Jenkins.

## Project Overview

This project demonstrates how to provision and manage AWS infrastructure using **Terraform**, then automate the infrastructure workflow using **Jenkins**.

The project began with deploying a static website on an Amazon EC2 instance using Terraform. After successfully provisioning the infrastructure, Jenkins was introduced to automate the Terraform workflow, including initialization, validation, planning, manual approval and applying infrastructure changes.

The goal was not just to deploy a web server, but to understand how Infrastructure as Code and automation work together in a practical cloud environment.

## What We Achieved

By the end of this project, we successfully:

- Provisioned an Amazon EC2 web server using Terraform.
- Configured an AWS Security Group to allow HTTP traffic on port 80.
- Installed and configured Apache automatically using EC2 user data.
- Deployed and accessed a working static webpage through the EC2 public IP.
- Migrated Terraform state from local storage to an Amazon S3 backend.
- Enabled S3 versioning, encryption and native state locking.
- Stored the project code in GitHub.
- Installed and configured Jenkins on a separate Ubuntu EC2 instance.
- Connected Jenkins to the GitHub repository.
- Created a Jenkins pipeline to automate Terraform operations.
- Configured Jenkins to authenticate with AWS through an EC2 IAM role.
- Introduced a manual approval stage before applying infrastructure changes.
- Re-ran Terraform to verify that the infrastructure matched the configuration, with no further changes reported.

## Architecture

The solution consists of two EC2 instances serving different purposes:

1. **Web Server EC2:** Hosts the Apache web server and static webpage.
2. **Jenkins EC2:** Runs the Jenkins automation server and executes the Terraform pipeline.

Terraform manages the web server infrastructure. Jenkins retrieves the Terraform configuration from GitHub and automates the deployment workflow. Terraform state is stored remotely in Amazon S3.

```text
                  DEVELOPER
                      |
                      v
               GitHub Repository
                      |
                      v
                Jenkins EC2
               (Ubuntu Server)
                      |
              Jenkins Pipeline
                      |
        +-------------+-------------+
        |             |             |
        v             v             v
    Terraform      Terraform     Manual
      Init         Validate     Approval
        |             |             |
        +-------------+-------------+
                      |
                      v
               Terraform Apply
                      |
                      v
                AWS Resources
                      |
             +--------+--------+
             |                 |
             v                 v
        Web Server EC2      Amazon S3
        Apache Website      Terraform State
```

Note: Jenkins accesses AWS through its attached IAM role. The S3 backend stores Terraform state and uses a lock file to coordinate Terraform operations.

## Technologies and Tools

| Technology | Purpose |
|---|---|
| AWS EC2 | Hosts the web server and Jenkins |
| AWS S3 | Stores Terraform remote state |
| AWS IAM | Controls AWS permissions |
| Terraform | Provisions and manages infrastructure |
| Jenkins | Automates Terraform execution |
| Git | Version control |
| GitHub | Hosts project source code |
| Ubuntu Linux | Jenkins server operating system |
| Amazon Linux 2023 | Web server operating system |
| Apache | Serves the static webpage |

## Project Structure

```text
terraform-aws-web-server/
│
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
├── outputs.tf
├── provider.tf
├── variables.tf
├── userdata.sh
└── Jenkinsfile
```

### File Descriptions

- **provider.tf:** Configures the AWS provider and S3 backend.
- **variables.tf:** Defines configurable Terraform variables.
- **main.tf:** Defines the AWS infrastructure resources and data sources.
- **outputs.tf:** Defines useful deployment outputs such as the instance ID and website URL.
- **userdata.sh:** Installs and configures Apache when the EC2 instance launches.
- **Jenkinsfile:** Defines the Jenkins pipeline stages.
- **.terraform.lock.hcl:** Records provider selections and checksums.
- **.gitignore:** Excludes Terraform working files, state files and other files that should not be committed.

## Prerequisites

Before attempting this project, ensure you have:

- An AWS account.
- An IAM identity with permissions to provision the required EC2 and S3 resources.
- Terraform installed.
- AWS CLI installed and configured.
- Git installed.
- A GitHub account.
- Basic familiarity with Linux and Terraform.

For the Jenkins phase, you will also need:

- An Ubuntu EC2 instance to host Jenkins.
- Java 21.
- Jenkins installed and running.
- Git, Terraform and AWS CLI installed on the Jenkins server.
- An EC2 IAM role with the permissions required by the pipeline.

Important: The S3 backend bucket must exist before Terraform can initialize against it. The bucket used in this project was `terraform-state-ufuoma`, in `us-east-1`. If reproducing the project, configure your own bucket and update the backend configuration accordingly.

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/ufuomaorieruo/terraform-aws-web-server.git
```

Navigate into the project directory:

```bash
cd terraform-aws-web-server
```

### 2. Configure AWS Access

Configure AWS credentials for your local environment using an appropriate IAM identity.

```bash
aws configure
```

Verify your AWS identity:

```bash
aws sts get-caller-identity
```

Do not commit AWS access keys or secret credentials to GitHub.

### 3. Initialize Terraform

```bash
terraform init
```

This initializes the Terraform working directory, downloads the required AWS provider and connects to the configured S3 backend.

### 4. Validate the Configuration

```bash
terraform validate
```

This checks the Terraform configuration for errors.

### 5. Review the Infrastructure Plan

```bash
terraform plan
```

Review the proposed infrastructure changes before proceeding.

### 6. Deploy the Infrastructure

```bash
terraform apply
```

Review and confirm the proposed changes when prompted.

Terraform provisions the EC2 instance and Security Group. The EC2 user data script installs and configures Apache automatically.

### 7. Retrieve the Deployment Outputs

```bash
terraform output
```

The output includes information such as the EC2 instance ID and website URL.

Open the website URL in a browser to verify the deployment.

### Expected Result

The browser should display the static webpage confirming that the infrastructure was successfully deployed.

![Deployed Website](screenshots/deployed-website.png)

Successfully deployed Apache webpage.

## Remote State Management

Terraform state was initially stored locally. It was later migrated to Amazon S3 to provide remote state storage.

The backend configuration used:

- S3 bucket: `terraform-state-ufuoma`
- State key: `terraform-aws-web-server/terraform.tfstate`
- AWS region: `us-east-1`
- Encryption: Enabled
- S3 native locking: Enabled

S3 versioning was also enabled to support recovery of previous state object versions.

This setup helps keep state separate from the source code and provides a shared backend for authorized Terraform operations.

![S3 Remote State](screenshots/s3-remote-state.png)

Terraform state object stored in Amazon S3.*

## Jenkins Automation

After successfully deploying the web server with Terraform, Jenkins was introduced to automate the infrastructure workflow.

### Why Jenkins?

Before Jenkins, Terraform commands were executed manually from PowerShell.

Jenkins made it possible to run the workflow through a single pipeline job, reducing repetitive manual execution and providing a consistent process.

### Jenkins Server Setup

A separate Ubuntu Server 24.04 EC2 instance was used to host Jenkins.

The Jenkins server was configured with:

- Jenkins
- Java 21
- Git
- Terraform
- AWS CLI

Jenkins was accessed through its web interface on port 8080.

![Jenkins Dashboard](screenshots/jenkins-dashboard.png)

 Jenkins dashboard.*

### AWS Authentication

The Jenkins EC2 instance was assigned an IAM role named `JenkinsTerraformRole`.

This allowed Jenkins to obtain temporary AWS credentials through the EC2 instance profile rather than storing long-lived AWS access keys in the Jenkinsfile.

The role had access to the Terraform S3 backend and the AWS permissions required for this lab.

### Pipeline Configuration

A `Jenkinsfile` was added to the GitHub repository.

The Jenkins job was configured to retrieve the project from GitHub using **Pipeline script from SCM**.

The pipeline executes these stages:

| Stage | Purpose |
|---|---|
| Checkout | Retrieves project files from GitHub |
| Terraform Format Check | Checks Terraform formatting |
| Terraform Initialize | Initializes Terraform and the backend |
| Terraform Validate | Checks the configuration |
| Terraform Plan | Previews and saves infrastructure changes |
| Approval | Waits for manual approval |
| Terraform Apply | Applies the approved saved plan |

### Pipeline Workflow

```text
Build Now
    |
    v
Checkout
    |
    v
Terraform Format Check
    |
    v
Terraform Init
    |
    v
Terraform Validate
    |
    v
Terraform Plan
    |
    v
Manual Approval
    |
    v
Terraform Apply
    |
    v
Build Result
```

![Jenkins Pipeline](screenshots/jenkins-pipeline.png)

Jenkins pipeline showing the executed stages.*

### Manual Approval

The pipeline includes a manual approval stage.

After Terraform generates a plan, Jenkins pauses and waits for approval before applying the proposed changes.

This gives the engineer an opportunity to review the planned changes and prevent unintended infrastructure modifications.

![Jenkins Approval](screenshots/jenkins-approval.png)

 Jenkins waiting for manual approval.*

## Troubleshooting and Lessons Learned

### 1. Unexpected Security Group Changes

During the first Jenkins execution, Terraform proposed changes to the existing Security Group.

Instead of approving the plan immediately, the build was aborted. The actual Security Group rules were inspected using the AWS CLI and compared with the Terraform configuration.

The unexpected rules were identified and the configuration was reviewed before running the pipeline again.

**Lesson:** Never approve a Terraform plan without understanding the changes it proposes.

### 2. Terraform Provider Lock File

Jenkins initially reported differences in the provider lock file because the project was initialized on Windows while the pipeline ran on Linux.

The lock file was updated to include the required platform checksums for both Windows and Linux.

The updated file was committed to GitHub, and the subsequent Jenkins initialization completed without the earlier warning.

**Lesson:** Account for the operating systems on which Terraform will run when managing provider lock files.

### 3. AWS Authentication

Jenkins required AWS access to manage infrastructure and interact with the S3 backend.

An EC2 IAM role was attached to the Jenkins server instead of storing permanent AWS access keys in the pipeline.

The identity was verified using:

```bash
aws sts get-caller-identity
```

**Lesson:** IAM roles provide a safer authentication approach for AWS workloads than embedding long-lived credentials in automation scripts.

## Testing and Results

After resolving the pipeline issues, the Jenkins job completed a Terraform apply operation.

The result reported:

```text
Apply complete! Resources: 0 added, 1 changed, 0 destroyed.
```

The website was opened in a browser to verify that it remained accessible.

The pipeline was then executed again. Terraform reported:

```text
No changes.

Your infrastructure matches the configuration.
```

This demonstrated that Terraform found no further differences between the desired configuration and the existing infrastructure during the subsequent plan.

![Successful Jenkins Build](screenshots/jenkins-success.png)

 Successful Jenkins build.

![Terraform No Changes](screenshots/terraform-no-changes.png)

*Screenshot: Terraform plan showing no changes.*


## Key Takeaways

This project provided practical experience in:

- Building AWS infrastructure with Terraform.
- Understanding Infrastructure as Code.
- Managing Terraform state remotely.
- Using Amazon S3 for state storage and locking.
- Version-controlling infrastructure code.
- Configuring Jenkins for infrastructure automation.
- Integrating Jenkins, GitHub, Terraform and AWS.
- Using IAM roles for AWS authentication.
- Reviewing Terraform plans before applying changes.
- Troubleshooting infrastructure and pipeline issues.
- Understanding repeatable infrastructure deployments.

## Possible Future Improvements

The project can be improved further by:

- Replacing broad IAM permissions with least-privilege policies.
- Using dedicated Jenkins agents instead of running builds on the controller.
- Adding automated security and vulnerability scanning.
- Improving the pipeline to skip approval and apply stages when there are no infrastructure changes.
- Adding pipeline notifications.
- Hardening Jenkins access and configuration.

## Repository

**GitHub:** https://github.com/ufuomaorieruo/terraform-aws-web-server

## Conclusion

What started as a Terraform project to provision a simple AWS web server evolved into an infrastructure automation project.

Terraform was used to define and manage the infrastructure, while Jenkins automated the process of validating, planning, reviewing and applying infrastructure changes.

The project demonstrates how Infrastructure as Code and automation can work together to make cloud infrastructure management more consistent and repeatable.