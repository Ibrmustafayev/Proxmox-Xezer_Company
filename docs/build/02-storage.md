# Step 2: ZFS mirror and NFS

[Previous: cluster](01-cluster.md) | [Docs](../README.md) / Build log / Step 2 | [Next: network](03-network.md)

**Goal:** one storage for both nodes that survives a dead disk.

## What I did

1. Installed ZFS on stor1. Debian builds the ZFS module on the machine itself, so I gave stor1 more RAM and CPU for this step.
2. Limited the ZFS read cache to 256 MiB, because stor1 has only 1 GB of RAM.
3. Created the mirror `tank` from two 30 GB disks, with three datasets: `vmdisks`, `backup` (12 GB limit) and `iso`.
4. Shared them over NFS, only with pve1 and pve2.
5. Added them in Proxmox: **Datacenter → Storage → Add → NFS**.

All commands for stor1: [`configs/stor1/setup.sh`](../../configs/stor1/setup.sh)

## Why only two addresses?

The firewall fw01 also has an address in this network, and traffic from the LAN and DMZ leaves through it. If the whole network could use the storage, a hacked guest might reach every VM disk. See [decision 2](../decisions/0002-zfs-and-nfs-for-shared-storage.md).

## Proof

**The mirror is healthy, with 28.6 GB usable and a limit for backups**
![ZFS mirror](../../screenshots/02-storage/01-zfs-mirror.png)

**All three storages are shared**
![NFS storages](../../screenshots/02-storage/02-nfs-storages.png)

**A template downloaded on pve1 is also visible on pve2**
![Shared template](../../screenshots/02-storage/03-shared-template.png)
