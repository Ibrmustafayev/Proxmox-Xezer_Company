# Step 8: Planned maintenance and storage failure

[Previous: migration](07-vmware-migration.md) | [Docs](../README.md) / Build log / Step 8

**Goal:** find out what really happens on a bad day, and measure it.

## Planned restart of pve1

I turned on **Node Maintenance** for pve1. HA moved fw01 and web01 to pve2 before the restart, and brought them back afterwards.

| | Crash | Planned |
|---|---|---|
| Website away | about 3 min 40 s | about 16 s |
| Why | HA must first be sure that the node is dead | The guests move while the node is still alive |

The website is a container, and containers must restart when they move. That's why the planned break isn't zero.

![Maintenance mode](../../screenshots/08-failure-tests/01-maintenance-mode.png)

## The storage server is down

I switched off stor1, the weakest point of the design.

- The cluster kept working, because pve1 and pve2 still had 2 of 3 votes.
- All NFS storages were unavailable, and so were the daily backups.
- I restored web01 from the safety copy on pve1's own disk, as container 211. nginx was running and the page was there.

**The restored copy. The shared storages in the tree are marked as unavailable.**
![Restored](../../screenshots/08-failure-tests/05-web-restored-local.png)

Steps: [The storage server is down](../runbooks/storage-server-down.md)

## What I learned

The monitoring didn't show this outage correctly, because its own disk was on stor1. It's in the list of [known limits](../known-limits.md).

<details>
<summary>More screenshots</summary>

**The timer during the planned restart**
![Timer](../../screenshots/08-failure-tests/02-maintenance-timer.png)

**Both guests are back on pve1**
![Back](../../screenshots/08-failure-tests/03-guests-back.png)

**The cluster without stor1**
![Without stor1](../../screenshots/08-failure-tests/04-stor1-down.png)

**Monitoring after the test**
![Monitoring](../../screenshots/08-failure-tests/06-monitoring-after.png)

</details>
