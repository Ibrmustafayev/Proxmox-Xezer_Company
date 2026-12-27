# Start and stop the lab

[Docs](../README.md) / Runbooks / Start and stop

The nodes need the storage before they can start guests, so the order matters.

## Start

1. **stor1**, and wait until it's ready
2. **pve1**
3. **pve2**

HA starts fw01 and web01. dns01, files01 and mon01 start in this order through **Start at boot**.

## Check

1. **Datacenter → Summary:** both nodes are online, and the cluster is quorate.
2. The storages `nfs-vms`, `nfs-backup` and `nfs-iso` have no question mark.
3. The monitoring page shows six green services.

## Stop

1. **pve2**
2. **pve1**
3. **stor1**, last

Don't suspend the machines in VMware. A cluster needs correct time and a constant connection.
