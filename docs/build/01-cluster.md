# Step 1: Two nodes and three votes

[Docs](../README.md) / Build log / Step 1 | [Next: storage](02-storage.md)

**Goal:** two Proxmox nodes that keep working when one of them dies.

## What I did

1. Created three machines in VMware Workstation. pve1 and pve2 have nested virtualization turned on, because VMs must run inside them.
2. Installed Proxmox VE on pve1 and pve2, switched to the no-subscription repository and updated both to the same version.
3. Installed Debian 13 on stor1, with only SSH and the standard tools.
4. Created the cluster `xezer` on pve1 and joined pve2.
5. Added stor1 as a **QDevice**, a third vote:

```bash
# on stor1
apt install corosync-qnetd
# on pve1 and pve2
apt install corosync-qdevice
# on pve1
pvecm qdevice setup 192.168.132.12
```

The setup needs root's SSH password login on stor1 for a moment. I turned it on only for this step.

## Why three votes?

A cluster decides by majority. With two votes, one dead node leaves 1 of 2, which isn't a majority, and the cluster stops making changes. With three votes, 2 of 3 are left, and work continues. See [decision 1](../decisions/0001-two-nodes-and-a-qdevice.md).

## Proof

| Both nodes on: 3 of 3 votes | pve2 off: 2 of 3 votes, still quorate |
|---|---|
| ![Three votes](../../screenshots/01-cluster/01-cluster-3-votes.png) | ![Two votes](../../screenshots/01-cluster/02-pve2-off-still-quorate.png) |

<details>
<summary>More screenshots</summary>

**Cluster summary**
![Cluster summary](../../screenshots/01-cluster/03-cluster-summary.png)

**Installer summary of pve1 and pve2** (email hidden)
![pve1](../../screenshots/01-cluster/04-pve1-install-summary.png)
![pve2](../../screenshots/01-cluster/04-pve2-install-summary.png)

**Hardware of pve1, pve2 and stor1 in VMware** (file paths hidden)

![pve1](../../screenshots/01-cluster/05-pve1-vm-settings.png)
![pve2](../../screenshots/01-cluster/06-pve2-vm-settings.png)
![stor1](../../screenshots/01-cluster/07-stor1-vm-settings.png)

</details>

## What went wrong

stor1 got a random address from DHCP. [How I fixed it](../problems-solved.md#7-the-storage-server-had-a-random-address)
