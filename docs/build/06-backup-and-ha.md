# Step 6: Backups, restore and high availability

[Previous: security](05-security.md) | [Docs](../README.md) / Build log / Step 6 | [Next: migration](07-vmware-migration.md)

**Goal:** no lost data, and a website that comes back by itself.

## Backups

I created two jobs. The second one keeps a copy away from stor1. The details are in [Storage and backups](../architecture/storage.md#backups).

![Backup jobs](../../screenshots/06-backup-ha/08-backup-jobs.png)

## Restore of one document

An employee deletes a contract, but another file was saved after the backup. Restoring the whole server would delete the newer file. So I restored a **copy** of files01 next to the original and took only the contract from it.

**Both files are there again.** The first line shows a problem that I [had to solve first](../problems-solved.md#2-two-servers-had-the-same-mac-address).
![Document restored](../../screenshots/06-backup-ha/07-document-restored.png)

Steps: [Restore one file](../runbooks/restore-one-file.md)

## High availability

fw01 and web01 are HA resources. To test it, I cut the power of pve1 while a [timer](../../scripts/outage-timer.ps1) asked the website for an answer.

| Time | What happened |
|---|---|
| 16:55:45 | Last sign of life from pve1 |
| 16:58:03 | HA starts web01 on pve2, and fw01 one second later |
| 16:59:26 | The website answers again |

HA waits for about two minutes on purpose. It must be sure that pve1 is really dead. Otherwise, two copies of web01 could write to the same disk.

**Both guests now run on pve2, and pve1 is marked as dead**
![HA on pve2](../../screenshots/06-backup-ha/06-ha-on-pve2.png)

<details>
<summary>More screenshots</summary>

**Daily backups on stor1**
![Daily backups](../../screenshots/06-backup-ha/01-nfs-backups.png)

**Safety copies on pve1 and pve2**
![pve1](../../screenshots/06-backup-ha/03-local-pve1.png)
![pve2](../../screenshots/06-backup-ha/02-local-pve2.png)

**HA before the test**
![HA before](../../screenshots/06-backup-ha/04-ha-resources.png)

**The end of the outage: 000 means no answer, 200 means the website works**
![Timer](../../screenshots/06-backup-ha/05-ha-outage-timer.png)

</details>

## What went wrong

- [The backup of web01 failed](../problems-solved.md#1-the-backup-of-web01-failed)
- [Two servers had the same MAC address](../problems-solved.md#2-two-servers-had-the-same-mac-address)
