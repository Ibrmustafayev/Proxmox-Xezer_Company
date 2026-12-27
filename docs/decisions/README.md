# Decisions

[Docs](../README.md) / Decisions

Each page explains one important choice: the situation, what I chose, and the price of that choice. The format is called an *architecture decision record* (ADR).

| # | Decision | Main reason |
|---|---|---|
| [1](0001-two-nodes-and-a-qdevice.md) | Two nodes and a QDevice, not three nodes | RAM |
| [2](0002-zfs-and-nfs-for-shared-storage.md) | ZFS and NFS for shared storage | Guests can move between nodes |
| [3](0003-openwrt-as-the-firewall.md) | OpenWrt as the firewall | Needs only 256 MB of RAM |
| [4](0004-vlans-on-one-cable.md) | VLANs on one cable, not one cable per network | Simple to extend |
| [5](0005-containers-first.md) | Containers first, VMs only when needed | RAM |
| [6](0006-second-backup-copy.md) | A second backup copy away from stor1 | No single place for disks and backups |
