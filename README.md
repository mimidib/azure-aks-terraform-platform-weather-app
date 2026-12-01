# Weather App on AKS: Multi-Environment Azure Platform with Terraform and GitHub Actions

- **Author:** Mimi Dib 
- **GitHub Link:** [mimidib](https://github.com/mimidib)
- **Date:** 2026-10-26

## Overview

This project deploys **Azure Kubernetes Service (AKS)** clusters and a **managed Redis DB** to support the Remix Weather Application (app provided by Algonquin College). It utilizes **GitHub Actions CI/CD pipelines** to automate the Terraform workflows.

Before completing a complex project with many moving parts, I always like to draw up a diagram to fully grasp the scope and complexity of each connecting piece. I find it helps me be mindful of the purpose of each section while being able to better consider the trade-offs I might need to consider along the way should I run into any blockers that require brainstorming a change of plans.

See the [Excalidraw](https://excalidraw.com) architecture diagram I created below, as well as a **Zoom-in** diagram to capture the logical and physical architectures of the Kubernetes platform.  

![Excalidraw Architecture Diagram](images/full-aks-tf-platform-weather-app-diagram.excalidraw.png)
*Full Architecture Diagram*  

![Excalidraw K8S Zoom-inArchitecture Diagram](images/aks-zoom-in-tf-platform-weather-app-diagram.excalidraw.png)
*K8S Zoom-in Architecture Diagram*

The infrastructure uses a remote Terraform backend, with the state file stored securely in **Azure Blob Storage** so multiple contributors can work on it safely. The Terraform code is organized into reusable modules to manage resources neatly and efficiently while abiding by the DRY Principle (Don't Repeat Yourself).

This project simulates a real-world scenario, with a code reviewer to approve/deny pull requests, and multiple environments to manage, namely: `dev`, `test`, and `prod`.

## GitHub Rulesets and Environment Protection

This section demonstrates how I achieved branch protection rules for the main branch. Using GitHub's **Rulesets** and **Environment protection rules** each requirement listed in the instructions (as well as some optional ones I added) was fulfilled as shown below.

![`prod` Environment protection rules](images/github-environment-branch-ruleset.png)  
*[X] Require pull request reviews before merging (no direct push to `main`)*  
*[X] Limit which branch can deploy to this environment: Limit `main` to deploy to `prod`*  



![Main Protection ruleset configurations](images/rule_set_main1.png)  
*[X] My Main Protection rulesets apply to the `Default` branch; `main`*


![`prod` Environment protection rules](images/rule_set_main2.png)  
*[X] Restrict deletions*


![`prod` Environment protection rules](images/rule_set_main3.png)  
*[X] Require at least one approving review before merging (no self-approval)*  
*[X] **optional** Require additional approval for unattributed Copilot pull requests*



![`prod` Environment protection rules](images/rule_set_main4.png)  
*[X] Require status checks to pass before merging*
*[X] Require branches to be up to date before merging*


---

## Challenges

### MissingSubscriptionRegistration Error

Executing the first `terraform apply` command resulted in a `MissingSubscriptionRegistration` error code `409 Conflict`. See the image below for the exact error message:  

![MissingSubscriptionRegistration Error](images/missingsubscriptionregistration.png)

Cause of the error as per [Microsoft Learn Documentation](https://learn.microsoft.com/en-us/azure/azure-resource-manager/troubleshooting/error-register-resource-provider?tabs=azure-cli#cause), was because I attempted to deploy the resource type `Microsoft.Storage` that has not yet been enabled for the (new) Azure subscription used. 

Solution:
- List the registration status of my subscription's resource providers whether they're `Registered` or `NotRegistered` using `az provider list --output table`  

![Solution output](images/missingsubscriptionregistration-solution.png)  

- To register, use the `az provider register` command: 

![Solution output](images/missingsubscriptionregistration-solution2.png)  

I go on to successfully deploy the storage account giving the validation to continue, and register the other required namespaces that result in the same error going forward as needed.

![Solution Validated](images/missingsubscriptionregistration-solution-validation.png)


### Bootstrap State Storage

An obvious issue I noticed with altering the design of this project to more closely resemble a real-life scenario was the storage location of the bootstrap state. Understandably, this file cannot be stored to github. This is because Terraform state is stored in plaintext and includes sensitive information like the storage account's access keys, so it should never be committed to a public repository. The backend bootstrap state is kept locally by design (chicken-and-egg). App state is remote in Azure Storage. 

In an enterprise, the backend bootstrap state would be managed or entirely avoided by some of the following strategies:
- Apply with the local state at first and then use `terraform init -migrate-state` to move the bootstrap's own state into the storage account it just created (under a separate key). The trade-off for this is running `destroy` on this storage account would delete the storage holding its own state.
- Use a managed backend state service like HCP Terraform (Terraform Cloud) or Scalr, env0, etc. to host the state.
- Big organization platform team landing zone method. These teams don't bootstrap anything themselves and instead they have these landing zones that automatically set up required components such as a subscription, network, RBAC and a ready made state storage account when the project is initialized. It is barely touched and very tightly protected.

For this project, local bootstrap state is the simplest choice. Migrating it into the backend storage would be the next step towards an enterprise-like solution.

---

## Credits

- **Project brief:** Prof. Robert McKenney, CST8918 – DevOps: Infrastructure as Code, Algonquin College
- **Remix Weather Application:** provided by the course as the sample app to deploy
- **Everything else:** Terraform modules, network design, AKS and Redis configuration, Kubernetes manifests, and GitHub Actions workflows were designed and built by me
