# The storage server is down

[Docs](../README.md) / Runbooks / The storage server is down

**Signs:** the `nfs-…` storages have a question mark, and guests freeze or show errors.

## First, try to bring stor1 back

This is almost always faster than a restore. When it's online, check the pool:

```bash
zpool status tank
```

Both disks should be `ONLINE`. Then check the guests and restart the ones that don't answer.

## If stor1 can't be repaired soon

fw01, files01 and web01 have a weekly copy on the local disk of a node.

1. Go to the node's **local → Backups** and select the backup.
2. Restore it with a **new ID**, tick **Unique**, and choose the storage **`local-lvm`**.
3. Give the copy a free address, start it, and check the service.
4. If the original won't come back, give the copy the original address.

I tested steps 1 to 3 with web01. Step 4 wasn't part of the test.

> [!WARNING]
> The original and the copy must never run with the same address. When stor1 returns, the original starts working again.
