# Capstone Project: Lay the Pipes and Post a Guard at the Gate

## 🏗️ Architecture Overview

This project implements an enterprise Hub-and-Spoke network topology in Azure region **Sweden Central (`swedencentral`)**, built with modular, reusable Terraform and delivered through a GitHub Actions GitOps pipeline.

All cross-spoke traffic is inspected by an **Azure Firewall Basic** in the central Hub. Direct spoke-to-spoke peering is not configured.

### Topology

* **Central Hub (`vnet-hub-sdc`, `10.0.0.0/16`):**
  * `AzureFirewallSubnet` (`10.0.2.0/26`) hosts Azure Firewall Basic (`afw-hub-sdc`, private IP `10.0.2.4`) governed by firewall policy `fwp-hub-sdc`.
  * `AzureFirewallManagementSubnet` (`10.0.3.0/26`) is required by the Basic SKU.
  * `snet-shared` (`10.0.1.0/24`) is reserved for shared services.
  * Log Analytics Workspace `law-hub-test-sdc` receives firewall diagnostic logs.
* **Spokes (`vnet-spoke1-sdc` `10.1.0.0/16`, `vnet-spoke2-sdc` `10.2.0.0/16`):** each has a workload subnet (`snet-workload`), an NSG that allows internal ICMP from `10.0.0.0/8`, a route table, and a private Linux VM (`Standard_D2as_v5`, no public IP).
* **Routing (UDRs):** each spoke's route table sends `10.0.0.0/8` to the firewall's private IP (`10.0.2.4`) as a virtual appliance next hop.
* **Peering:** Hub ↔ each spoke, bidirectional, with forwarded traffic enabled.

### Diagram

```mermaid
flowchart TB
    subgraph Azure["Azure Region: Sweden Central (swedencentral)"]
        subgraph HUB["Hub VNet: vnet-hub-sdc (10.0.0.0/16)"]
            direction TB
            FW["Azure Firewall Basic<br/>Private IP: 10.0.2.4<br/>AzureFirewallSubnet (10.0.2.0/26)"]
            FWMGMT["Firewall Management<br/>AzureFirewallManagementSubnet (10.0.3.0/26)"]
            SHARED["Shared Services<br/>snet-shared (10.0.1.0/24)"]
            LAW["Log Analytics Workspace<br/>law-hub-test-sdc"]
            FW -->|Diagnostic Logs| LAW
        end

        subgraph SPOKE1["Spoke 1: vnet-spoke1-sdc (10.1.0.0/16)"]
            S1_SUBNET["snet-workload (10.1.1.0/24)"]
            S1_VM["Linux VM: vm-spoke1-sdc<br/>10.1.1.4 (Standard_D2as_v5)"]
            S1_NSG["NSG: nsg-spoke1-sdc<br/>Allow ICMP from 10.0.0.0/8"]
            S1_UDR["Route Table: rt-spoke1-sdc<br/>10.0.0.0/8 -> 10.0.2.4"]
            S1_SUBNET --- S1_VM
            S1_SUBNET --- S1_NSG
            S1_SUBNET --- S1_UDR
        end

        subgraph SPOKE2["Spoke 2: vnet-spoke2-sdc (10.2.0.0/16)"]
            S2_SUBNET["snet-workload (10.2.1.0/24)"]
            S2_VM["Linux VM: vm-spoke2-sdc<br/>10.2.1.4 (Standard_D2as_v5)"]
            S2_NSG["NSG: nsg-spoke2-sdc<br/>Allow ICMP from 10.0.0.0/8"]
            S2_UDR["Route Table: rt-spoke2-sdc<br/>10.0.0.0/8 -> 10.0.2.4"]
            S2_SUBNET --- S2_VM
            S2_SUBNET --- S2_NSG
            S2_SUBNET --- S2_UDR
        end
    end

    HUB <==>|"Peering<br/>Forwarded traffic enabled"| SPOKE1
    HUB <==>|"Peering<br/>Forwarded traffic enabled"| SPOKE2
```

---

## 📁 Repository Layout

```
.
├── main.tf                  # Root: hub module + for_each over spokes
├── providers.tf             # azurerm provider, remote state backend (OIDC)
├── outputs.tf
├── modules/
│   ├── hub/                 # Hub VNet, subnets, Firewall, policy, Log Analytics
│   └── spoke/               # Spoke VNet, NSG, route table, VM, peering
└── .github/workflows/
    └── terraform.yml        # GitOps pipeline
```

The root module deploys the hub once, then instantiates the spoke module for every entry in `var.spokes_config`. Adding a spoke is a configuration change, not new code.

---

## 🚦 GitOps Pipeline & Security

Delivery runs on **GitHub Actions** and authenticates to Azure with passwordless **OpenID Connect (OIDC)** federation, so no client secrets are stored.

* **Pull requests to `main`:** `terraform init`, `terraform validate` and `terraform plan`, followed by a comment on the PR.
* **Merges to `main`:** the plan is saved as an artifact. The apply job then waits for manual approval on the protected `test` GitHub Environment and runs `terraform apply` on that exact plan.
* **Concurrency:** applies are serialized and never cancelled mid-run.
* **State:** stored in Azure Storage (`stcapstoneu08tfstate`) with Microsoft Entra ID authentication and state locking.

> **Note:** the `terraform fmt` check is temporarily disabled (see commit `21dd82e`). Run `terraform fmt -recursive` locally before pushing.

---

## 🚀 Usage

Prerequisites: Terraform `>= 1.5`, Azure CLI, and access to the subscription and state storage account.

```bash
az login
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

Day-to-day changes should go through a pull request so the pipeline plans and applies them.

---

## ✅ Verifying the Firewall Path

The VMs have no public IP, so use Azure Run Command from your own machine.

```bash
# Ping spoke 2 from spoke 1. This should succeed through the firewall.
az vm run-command invoke \
  --resource-group <resource-group> \
  --name vm-spoke1-sdc \
  --command-id RunShellScript \
  --scripts "ping -c 4 10.2.1.4"
```

Then check the firewall logs in `law-hub-test-sdc` to confirm the traffic was inspected.

---

## 🧹 Cleanup

```bash
terraform destroy
```

Azure Firewall and the VMs are billed while they exist, so destroy the environment when you're finished.
