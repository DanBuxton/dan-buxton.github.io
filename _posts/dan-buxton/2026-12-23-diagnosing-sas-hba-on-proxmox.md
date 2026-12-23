---
title: "Troubleshooting a SAS HBA that does not appear in Proxmox"
date: 2026-12-23 10:00:00 +0000
categories: [Homelab, Storage]
tags: [proxmox, truenas, pcie, hba, zfs, storage]
description: Working through PCIe enumeration, driver attachment and disk discovery as separate checks.
---

One of the things I recently ran into when adding a SAS host bus adapter (HBA) was that the slot appeared in Linux's PCIe tree, but the controller itself initially did not. The controller later appeared. This was useful progress, but it wasn't enough to establish that the disks were visible or that the storage was ready to move.

It helps to separate PCIe detection from driver attachment, disk discovery and pool recovery.

## 1. Is the device enumerated?

On the Proxmox host, start with:

```bash
lspci -tv
lspci -nnk
```

The first gives the PCIe hierarchy. The second includes device IDs and kernel driver information. Look for the actual HBA endpoint, rather than only the upstream root port.

If the root port has no negotiated link and no endpoint, the operating system has not established the link to that device. That is a different problem from a detected HBA with no disks attached.

Inspect the relevant PCIe device with:

```bash
lspci -vv -s 03:00.0
```

Replace the example address with the address from your own system. PCIe link status and the PCIe tree can narrow down where detection is failing. A single successful enumeration does not establish that the card appears reliably on subsequent boots.

## 2. Which driver owns the controller?

Check `lspci -nnk` for the driver in use and inspect the current boot's kernel log:

```bash
journalctl -k -b
```

If the HBA is passed through to a TrueNAS VM, the host may own it via VFIO rather than a storage driver. In that arrangement, the disks should be discovered inside the guest; their absence from the host's disk list is not evidence of a fault.

If the host itself owns the storage controller, check disk visibility there instead:

```bash
lsblk -o NAME,SIZE,TYPE,MODEL
```

This is an inspection step; it does not modify the disks.

## 3. Confirm storage independently

A detected controller is not the same as verified access to a storage pool. Check that the expected disks are visible in the intended host or guest. For a controller move, I would test with a spare disk before moving an existing pool and confirm that a representative set of important files can actually be restored from an independent backup.

Check memory or hardware error messages separately as well. Resolving PCIe detection does not establish that the rest of the system is stable.

If moving an intact ZFS pool to a new TrueNAS installation, use the pool import workflow rather than creating a new pool. Do not initialise or format disks merely to diagnose a recognition problem.

## Further reading

- [Proxmox PCI passthrough documentation](https://pve.proxmox.com/wiki/PCI_Passthrough)
- [TrueNAS: importing an existing pool](https://www.truenas.com/docs/scale/25.04/scaletutorials/storage/importpoolscale/)
