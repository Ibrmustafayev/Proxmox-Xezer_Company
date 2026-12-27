# Test results

[Docs](README.md) / Test results

All tests were done on 22 to 27 December 2026.

## When something breaks

| Test | Result | Proof |
|---|---|---|
| pve2 is switched off | The cluster keeps 2 of 3 votes and continues to work | [Votes](../screenshots/01-cluster/02-pve2-off-still-quorate.png) |
| pve1 loses power | fw01 and web01 start on pve2 by themselves. The website is back after about **3 min 40 s**. | [Timer](../screenshots/06-backup-ha/05-ha-outage-timer.png), [HA page](../screenshots/06-backup-ha/06-ha-on-pve2.png) |
| pve1 needs a planned restart | The website is away for about **16 s** when the guests leave pve1 | [Timer](../screenshots/08-failure-tests/02-maintenance-timer.png), [HA page](../screenshots/08-failure-tests/01-maintenance-mode.png) |
| An employee deletes a document | The file is restored, and newer files stay | [Restore](../screenshots/06-backup-ha/07-document-restored.png) |
| stor1 is switched off | The cluster keeps working. web01 is restored from the copy on pve1's own disk. | [Summary](../screenshots/08-failure-tests/04-stor1-down.png), [Restored copy](../screenshots/08-failure-tests/05-web-restored-local.png) |

**How the times were measured**

- **Crash:** from the last sign of life of pve1 on the HA page (16:55:45) to the first answer of the website (16:59:26). The timer screenshot doesn't show the start, so the result is approximate.
- **Planned restart:** the timer asked the website about every 2 to 4 seconds. The first failed answer was at 20:19:44 and the next good one at 20:20:00. When the guests moved back to pve1, there was another short break, which isn't in the screenshot.
- **stor1:** the restored website was checked inside the new container. Visitors weren't sent to it.

## Who can reach what

`OPEN` and `BLOCKED` are results of the [port check](../scripts/port-check.sh). Every test has at least one target that must be open, so a broken test can't look like a good firewall.

| From | To | Result |
|---|---|---|
| web01 (DMZ) | Internet, port 80 | OPEN |
| web01 (DMZ) | Proxmox web page, port 8006 | BLOCKED |
| web01 (DMZ) | Storage server, port 2049 | BLOCKED |
| client01 (LAN) | Internet, port 80 | OPEN |
| client01 (LAN) | Website, by name | Works |
| client01 (LAN) | Proxmox web page, port 8006 | BLOCKED |
| client01 (LAN) | SSH on web01 | BLOCKED |
| client01 (LAN) | Login page of fw01 | BLOCKED |
| client01 (LAN) | files01: shared folder | OPEN |
| client01 (LAN) | files01: SSH | BLOCKED |
| client01 (LAN) | dns01: DNS | OPEN |
| client01 (LAN) | dns01: SSH | BLOCKED |

Proof: [web01](../screenshots/04-services/02-web01-firewall-check.png), [client01](../screenshots/04-services/06-client01-share-and-firewall.png), [website by name](../screenshots/04-services/07-client01-website-by-name.png), [fw01 login page](../screenshots/05-security/06-firewall-page-closed.png), [servers before](../screenshots/05-security/07-before-guest-firewall.png) and [after](../screenshots/05-security/08-after-guest-firewall.png)
