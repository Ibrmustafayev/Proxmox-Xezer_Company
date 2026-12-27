# Storage and backups

[Docs](../README.md) / Architecture / Storage and backups

## Shared storage

stor1 has two 30 GB disks in a ZFS mirror. Everything is written to both disks, so 28.6 GB is usable and one disk can fail without data loss. The nodes use the storage over NFS.

| Dataset on stor1 | Name in Proxmox | Content | Limit |
|---|---|---|---|
| `tank/vmdisks` | `nfs-vms` | Disks of all VMs and containers | none |
| `tank/backup` | `nfs-backup` | Daily backups | 12 GB |
| `tank/iso` | `nfs-iso` | ISO images and container templates | none |

Because the disks are shared, a guest can move to another node without copying its disk. That's also what makes HA possible.

## Backups

```mermaid
flowchart LR
    G[All guests<br>except client01] -->|Daily, 21:00<br>keep 2| N[(stor1<br>nfs-backup)]
    I[fw01, files01, web01] -->|Sunday, 20:00<br>keep 1| L[(Local disk of<br>pve1 and pve2)]
```

The guest disks and the daily backups are both on stor1. If stor1 dies, both are lost. That's why the three most important guests have a second copy on the local disks of the nodes.

| If this happens | Restore from | Newest data can be this old |
|---|---|---|
| A file or a guest is lost | Daily backup | About 1 day |
| stor1 is lost | Weekly safety copy (fw01, files01, web01 only) | About 1 week |

client01 isn't in a backup job. It holds no important data and can be rebuilt.

## Good to know

- **Extra container disks aren't in a backup by default.** The documents on files01 are on a separate disk (`mp0`), so its **Backup** option had to be turned on.
- **Containers use suspend mode here.** Their raw disks on NFS can't make snapshots. Proxmox copies the files first and pauses the container only for the last changes. fw01 is a VM with a qcow2 disk and uses snapshot mode.
