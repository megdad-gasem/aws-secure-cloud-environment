# Sallah-Ha (صلّحها) Web Platform & Secure AWS Cloud Infrastructure

This repository contains the Product Requirement Document (PRD) for the **Sallah-Ha (صلّحها)** Web Platform alongside Infrastructure as Code (IaC) written in Terraform to automate the deployment of a secure data encryption environment on AWS.

---

## 📋 Project Documentation

* **Product Requirement Document (PRD):** See [`PRD.md`](./PRD.md) for the comprehensive execution plan, functional requirements, technical architecture, and execution roadmap for the Sallah-Ha Web Platform.

---

## 🛡️ Infrastructure & Security Features Implemented
* **AWS KMS Master Key:** Created a customer-managed KMS key for centralized cryptographic control.
* **Storage Encryption:** Deployed an Amazon EBS Volume with mandatory encryption enabled (`encrypted = true`).
* **Resource Linking:** Dynamically associated the EBS volume with the custom KMS key using Terraform resource referencing (`aws_kms_key.secure_project_key.arn`).
* **Resource Tagging:** Implemented standard tagging structures for production environment tracking.

---

## 🚀 Architecture Components
* `PRD.md` - Product Requirement Document for the Sallah-Ha Web Platform.
* `provider.tf` / `main.tf` - Defines the AWS provider configuration (us-east-1).
* `aws_kms_key` & `aws_kms_alias` - Deploys the master key and its readable alias.
* `aws_ebs_volume` - Deploys the secure storage resource.

---

## 🛠️ Tools Used
* **Terraform** (Infrastructure as Code)
* **AWS CloudShell / CLI**
* **Git & GitHub**
