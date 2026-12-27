# 2. ZFS and NFS for shared storage

[Decisions](README.md)

**Situation:** HA works only if the other node can reach the disk of a guest. So the disks can't be only inside one node.

| Option | Why not |
|---|---|
| Local disks with replication | Copies are always a little old, so a crash can lose the newest data |
| Ceph | Needs three or more nodes and much more RAM |

**Decision:** one storage server with a ZFS mirror, shared over NFS. Only pve1 and pve2 may use it.

**Result**

- Guests move between nodes without copying their disks.
- One disk can fail without data loss.
- stor1 is a single point of failure. This is the biggest [known limit](../known-limits.md).
- Proxmox works as root, so the share uses `no_root_squash`. That's why only two addresses are allowed.
