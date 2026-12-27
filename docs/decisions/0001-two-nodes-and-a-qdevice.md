# 1. Two nodes and a QDevice, not three nodes

[Decisions](README.md)

**Situation:** a cluster needs a majority of votes. With only two nodes, one failure stops the cluster. The usual answer is three Proxmox nodes, but the laptop has only 8 GB of RAM.

**Decision:** two Proxmox nodes, and a QDevice on the storage server as the third vote.

**Result**

- One node can fail, and the cluster still has 2 of 3 votes.
- The third vote needs almost no RAM.
- If stor1 and one node fail together, the cluster stops. Because stor1 also holds the disks, the guests wouldn't work in that case anyway.
