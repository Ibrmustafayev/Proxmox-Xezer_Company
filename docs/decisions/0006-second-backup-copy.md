# 6. A second backup copy away from stor1

[Decisions](README.md)

**Situation:** the disks of the guests and the daily backups are both on stor1. If it dies, both are lost.

**Decision:** a second job saves fw01, files01 and web01 once a week to the local disks of pve1 and pve2.

**Result**

- The most important guests can be restored without stor1. I [tested this with web01](../build/08-failure-tests.md#the-storage-server-is-down).
- The copy can be up to one week old.
- The other guests aren't included. They hold little data and can be rebuilt.
- Everything is still in one place. A real company also needs a copy in another building.
