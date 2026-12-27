# Documentation

[Back to the main page](../README.md)

## Architecture: what was built

- [Overview](architecture/overview.md): machines, guests, addresses and versions
- [Network](architecture/network.md): VLANs, bridges and firewall rules
- [Storage and backups](architecture/storage.md): ZFS, NFS and the two backup jobs
- [Security](architecture/security.md): firewalls, roles and 2FA

## Build log: how it was built

| Step | Topic |
|---|---|
| [1](build/01-cluster.md) | Two nodes and three votes |
| [2](build/02-storage.md) | ZFS mirror and NFS |
| [3](build/03-network.md) | VLANs and the firewall |
| [4](build/04-services.md) | Website, DNS, files, employee PC, monitoring |
| [5](build/05-security.md) | Roles, 2FA and the Proxmox firewall |
| [6](build/06-backup-and-ha.md) | Backups, restore and high availability |
| [7](build/07-vmware-migration.md) | Moving a server from VMware |
| [8](build/08-failure-tests.md) | Planned maintenance and storage failure |

## Decisions: why it was built this way

- [All decisions](decisions/README.md)

## Runbooks: how to operate it

- [Start and stop the lab](runbooks/start-and-stop.md)
- [Maintenance on a node](runbooks/node-maintenance.md)
- [Restore one file](runbooks/restore-one-file.md)
- [The storage server is down](runbooks/storage-server-down.md)

## Results

- [Test results](test-results.md)
- [Problems I solved](problems-solved.md)
- [Known limits](known-limits.md)
