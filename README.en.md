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

Once the outer Windows Server host, **AZLHOST**, has been deployed according to the PDF guide and is accessible, the guide and scripts are cloned directly onto that host into `C:\AZL`. But that’s all covered in the guide ;-)
