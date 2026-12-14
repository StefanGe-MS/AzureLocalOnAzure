[README in Deutsch](https://github.com/StefanGe-MS/AzureLocalOnAzure/blob/main/README.md)
# Azure Local in Azure – Build It and Understand It

A step-by-step guide to a hyperconverged, two-node cluster in connected mode – using nested virtualization, with no dedicated lab hardware required.

> **For labs, learning, and demos only:** The nested Azure Local environment described here is not supported by Microsoft. It is not suitable for production use or representative performance and availability testing. The Azure resources deployed for this lab incur charges.

The complete [step-by-step PDF guide](Azure_Local_Step_for_Step_Guide_v2.en.pdf) and the supporting [PowerShell scripts](Scripts/) are included in this repository.

> **Both the complete PDF guide and the lab scripts are required to build the lab. This README alone is not sufficient. Clone the entire repository to `C:\AZL` on AZLHOST. This path is mandatory: Subsequent steps and scripts depend on it and will fail if a different location is used without making the corresponding changes.**

## A Hyper-V Lab in Azure

The foundation is an Azure VM running Windows Server 2025, with 16 vCPUs and 128 GiB of RAM. Hyper-V is configured on this VM with nested virtualization, allowing additional virtual machines to run inside the Azure VM.

These nested VMs differ from regular Azure VMs: Initially, they are managed exclusively by Hyper-V and are not automatically represented as separate Azure resources. Operating system installation, configuration, and updates remain the lab operator's responsibility. From the guests' perspective, the environment resembles a Hyper-V server in an on-premises datacenter. Depending on the network configuration, they can access the internet, other lab VMs, or reachable external systems.

This makes it possible to test operating systems and configurations that are not available as ready-made Azure images or are not intended to run directly as Azure VMs, provided they can technically run on Hyper-V. However, technical compatibility does not imply official support. For general experimentation, the guide can be followed up to the point where the Hyper-V host is operational. The subsequent Azure Local installation is a specific use case built on that platform.

## Building Azure Local on Top

For the Azure Local lab, two Hyper-V VMs are created, booted from the Azure Local ISO, and installed as cluster nodes. Each node provides compute resources, memory, and virtual disks. Storage Spaces Direct combines the data disks into a shared storage pool with redundancy across both nodes. The result is a hyperconverged environment in which compute and storage run on the same nodes.

The cluster is deployed in connected mode and operated using Azure-connected management workflows. It can host small test workloads, provide hands-on experience with management tasks, and support demos and functional proofs of concept.

To limit Azure storage requirements and the associated fixed costs, the lab uses dynamically expanding virtual disks. Each cluster node is allocated a 512 GiB Premium SSD containing six virtual data disks, each with a nominal capacity of 1 TiB. The VHDX files grow only as data is written. This deliberate overprovisioning does not create additional storage space: The actual available capacity remains the limiting factor. It should be sufficient for small lab workloads; larger workloads require expanding the Azure disks. During operation, the actual free space on the Azure VM's managed disks should be monitored.

## Build It Step by Step Instead of Starting with a Finished Environment

Jumpstart [LocalBox](https://jumpstart.azure.com/azure_jumpstart_localbox) already provides a largely automated Azure Local evaluation environment. This lab deliberately takes a different approach: The goal is not only to work with a completed cluster, but also to understand how it is built. It also uses a smaller host than the 32-vCPU sizes currently specified for LocalBox.

Screenshots and detailed explanations in the PDF guide walk through each step. Supporting PowerShell scripts handle repetitive, error-prone tasks without hiding their purpose. Small differences in networking, name resolution, and node preparation can cause validation or installation failures later. The guide is intended to avoid these pitfalls while explaining what matters. Performing and understanding the steps firsthand makes them easier to remember than a fully automated deployment.

## Downloading the Guide and Scripts

Once the outer Windows Server host, **AZLHOST**, has been deployed according to the PDF guide and is accessible, the guide and scripts are cloned directly onto that host into `C:\AZL`.

Clone the entire repository rather than downloading individual scripts. This ensures that the complete documentation and the corresponding lab scripts are available together in the expected directory structure. **Keep the destination path as `C:\AZL`**, because subsequent steps and scripts rely on this location.

### 1. Clone the Git Repository into C:\AZL

Git must be installed. First, check its availability in PowerShell on **AZLHOST**:

```powershell
git --version
```

If Git is not installed, it can be installed from [Git for Windows](https://git-scm.com/downloads/win). Open a new PowerShell session after installation.

The destination folder, `C:\AZL`, must either not exist or be empty. Git creates it automatically when cloning:

```powershell
git clone https://github.com/StefanGe-MS/AzureLocalOnAzure.git C:\AZL
Set-Location C:\AZL
```

The PDF guide is then available in the repository's root directory, and the scripts are in `C:\AZL\Scripts`. Cloning **does not download the Azure Local ISO** or run any scripts automatically.

### 2. Manually Download the Azure Local Installation ISO

The ISO is not included in this repository. It must be downloaded separately from the Azure portal and saved on **AZLHOST** in `C:\AZL`.

1. Open the [Azure portal](https://portal.azure.com/) and navigate to **Azure Local → Get started → Download software**.
2. Select the intended subscription and version **2610**.
3. Accept the license terms and click **Download**.
4. Save the ISO to the following path:

```text
C:\AZL\AzureLocal24H2.26100.32230.LCM.12.2610.0.3098.x64.en-us.iso
```

Downloading through the portal requires an eligible Azure account, a subscription, and the necessary permissions. The prerequisites are described in the [official download instructions](https://learn.microsoft.com/en-us/azure/azure-local/deploy/download-23h2-software?view=azloc-2610).

> **Version note:** The guide and the ISO path configured in the script refer to version **2610**. If a newer ISO or an ISO with a different filename is used, update the `$OSInstallIsoPath` variable in [`06 - VMs anlegen.ps1`](Scripts/06%20-%20VMs%20anlegen.ps1) to match the actual full file path. Simply renaming a different ISO is not a substitute for this change. When using a newer version, also check its deployment requirements and compatibility with the guide.

### 3. Update the Azure Arc Onboarding Settings

Before running [`09 - in VM - ARC Onbording.ps1`](Scripts/09%20-%20in%20VM%20-%20ARC%20Onbording.ps1), replace the existing environment-specific values in the script. In particular, the **subscription ID** and **resource group name** must refer to the intended target environment. The **tenant ID** and **region** must also be checked and updated as needed:

```powershell
$Subscription = "<SUBSCRIPTION-ID>"
$RG = "<RESOURCE-GROUP-NAME>"
$Tenant = "<TENANT-ID>"
$Region = "eastus"
```

`eastus` means **East US**. Not every Azure region supports Azure Local deployment; the selected region must meet the requirements of the version being used.

As described in the PDF guide, this script runs **inside each Azure Local node VM**, not on AZLHOST. During device-code sign-in, open the displayed URL and enter the provided code to complete authentication.

### 4. Follow the Step-by-Step Guide

Continue with the [PDF guide](Azure_Local_Schritt_fuer_Schritt_Anleitung_v2.pdf). It explains the sequence, required restarts, and where each script must run. Read the scripts before running them and adapt them to the intended environment. Do not simply run every file in sequence.

## Understanding the Limitations and Costs

The nested Azure Local environment described here is not supported by Microsoft. It is intended exclusively for experimentation, learning, and demonstrations. It is not suitable for production use or representative performance and availability testing. Both cluster nodes run on the same Azure host and therefore do not provide independent physical failure domains.

As a cost reference, a `Standard_E16s_v5` running Windows Server in **Sweden Central** costs approximately **EUR 0.98 per running hour** with Azure Hybrid Benefit. Two 512 GiB Premium SSDs cost approximately **EUR 147 per month** in total. The OS disk, networking services, and any additional licensing or service charges are extra.

> These figures are taken from the source document and reflect Azure retail list prices as of **December 9, 2026**, using pay-as-you-go pricing with Azure Hybrid Benefit, before tax. They are not a binding price quote. Azure Hybrid Benefit requires eligible licenses. Check current prices and license eligibility before deployment.

Storage is not the right place to cut corners: This lab deliberately uses Premium SSDs. Cheaper HDDs significantly slow down the nested environment. In the worst case, excessive storage latency can cause cluster deployment to fail. Lower storage costs can therefore come at the expense of usability, while longer installation and waiting times generate additional compute charges.

After completing the exercises, shut down the lab gracefully, then stop and **deallocate** the outer Azure VM in Azure. Only deallocation stops compute billing. Provisioned disks and any other chargeable services continue to incur costs. This allows the lab to be used on demand without keeping the host running continuously.

Cost basis: Azure retail list prices as of December 9, 2026, pay-as-you-go, with Azure Hybrid Benefit, before tax. Sources: Azure Retail Prices API, VM state billing, and the limitations of virtual Azure Local deployments.
