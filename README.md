# 🚀 AWS Automated Web Infrastructure via Terraform

[![Terraform Version](https://img.shields.io/badge/Terraform-%3E%3D_1.5.0-623CE4?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS Provider](https://img.shields.io/badge/AWS-Provider_~%3E_5.0-FF9900?logo=amazon-aws&logoColor=white)](https://aws.amazon.com/)
[![Security](https://img.shields.io/badge/Security-IMDSv2_Enforced-success?logo=securityscorecard&logoColor=white)]()
[![License](https://img.shields.io/badge/License-MIT-blue.svg)]()

A production-ready, highly secure **Infrastructure as Code (IaC)** blueprint that fully automates the provisioning of a public-facing web server environment on AWS. Designed as a foundational DevOps portfolio piece, this project eliminates manual configuration by programmatically building an isolated network, setting up secure compute metadata access, and bootstrapping a live application.

---

## 🏗️ Architecture Overview

The codebase spins up a modular, isolated architecture within the **AWS eu-north-1 (Stockholm)** region:

* **Virtual Private Cloud (VPC):** A dedicated `10.0.0.0/16` network isolation boundary.
* **Public Routing Subnet:** A `10.0.1.0/24` subnet mapped directly to an Internet Gateway for handling external inbound traffic.
* **Automated Compute (EC2):** A scalable `t3.micro` virtual server powered by the absolute latest official Ubuntu 22.04 LTS Machine Image (AMI).
* **Dynamic Provisioning:** Shell bootstrapping that automatically updates, installs, and starts an Nginx web daemon upon resource allocation.
* **Vulnerability Hardening:** Strict enforcement of **Instance Metadata Service Version 2 (IMDSv2)** to mitigate modern cloud Server-Side Request Forgery (SSRF) exploitation vectors.

---

## ⚙️ Repository Structure

```hl
├── main.tf               # Core AWS resource definitions (VPC, Subnet, IGW, EC2)
├── providers.tf          # Terraform binaries constraint and AWS initialization
├── variables.tf          # Configurable parameters for regions, names, and CIDRs
├── outputs.tf            # Dynamic operational telemetry exported after deployment
├── .terraform
