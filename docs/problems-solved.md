# Problems I solved

[Docs](README.md) / Problems I solved

The most useful part of the project. Each problem has the symptom, the cause, the fix and the lesson.

## 1. The backup of web01 failed

- **Symptom:** the daily job failed with `rsync: [generator] set_acl: ... Operation not supported (95)`. The backup of fw01 in the same job was fine.
- **Cause:** web01 can't make a snapshot, so Proxmox first copied its files to a temporary folder. That folder was on the NFS storage, which couldn't store Linux ACLs.
- **Fix:** use the node's own disk for the temporary folder, on both nodes: `tmpdir: /var/tmp` in [`/etc/vzdump.conf`](../configs/pve/vzdump.conf).
- **Lesson:** read the log and check that every backup file exists. A created job isn't a working backup.

## 2. Two servers had the same MAC address

- **Symptom:** I restored a copy of files01 with a new IP address, but files01 couldn't reach it: `NT_STATUS_HOST_UNREACHABLE`.
- **Cause:** a restored guest keeps the MAC address of the original. In one network, every machine needs its own.
- **Fix:** changed the MAC address of the copy. The connection worked immediately.
- **Lesson:** tick **Unique** when you restore a copy next to the original. The [monitoring history](../screenshots/07-migration/07-monitoring-history.png) shows two short breaks of the real files01 at that time, so the copy probably disturbed it too.

## 3. Some services didn't start after a restart

- **Symptom:** after the whole lab was switched off and on, the monitoring page didn't open. In legacy01, Proxmox showed [Guest Agent not running](../screenshots/07-migration/08-agent-not-running.png).
- **Cause:** most likely, dns01, files01 and mon01 stayed off, because **Start at boot** wasn't set. Without dns01, legacy01 couldn't download the guest agent.
- **Fix:** started the containers, turned on **Start at boot** with dns01 first, and installed the agent again.
- **Lesson:** a system isn't finished until it survives a restart.

## 4. VMware exported three files instead of one

- **Symptom:** the Proxmox upload window didn't show the exported server.
- **Cause:** VMware had created an OVF, which is three separate files (`.ovf`, `.mf`, `.vmdk`). I needed one `.ova` file.
- **Fix:** checked the files against their checksums and packed them into one archive. An OVA is a normal `tar` file with the `.ovf` first.
- **Lesson:** OVF and OVA hold the same data. Only the packaging is different.

## 5. A firewall rule had the wrong zone

- **Symptom:** the rule that lets employees open the website looked right, with the correct address and port.
- **Cause:** its destination zone was `wan` instead of `dmz`, so it would never match.
- **Fix:** changed the zone and tested the rule later from client01.
- **Lesson:** reading a rule isn't enough. Test it from the real place.

## 6. Working connections looked blocked

- **Symptom:** a test from web01 showed that even the Internet was blocked, although updates worked.
- **Cause:** two mistakes in the test. The first target was blocked outside my lab, even from the laptop, and the time limit of 3 seconds was too short.
- **Fix:** used another target and a limit of 10 seconds. The [port check](../scripts/port-check.sh) now does this.
- **Lesson:** a test needs one result that must be positive. If everything is blocked, the test itself may be wrong.

## 7. The storage server had a random address

- **Symptom:** stor1 had the address `.143` instead of `.12`.
- **Cause:** the Debian installer used DHCP.
- **Fix:** set a [static address](../configs/stor1/interfaces) before anything used the storage.
- **Lesson:** if the address of the storage changes, every guest loses its disk.

## 8. The OpenWrt download was incomplete

- **Symptom:** the checksum of the disk image didn't match.
- **Cause:** the download had stopped too early.
- **Fix:** downloaded the missing part and checked again.
- **Lesson:** always compare the checksum of an image before you use it.
