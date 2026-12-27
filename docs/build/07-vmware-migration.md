# Step 7: Moving a server from VMware

[Previous: backups and HA](06-backup-and-ha.md) | [Docs](../README.md) / Build log / Step 7 | [Next: failure tests](08-failure-tests.md)

**Goal:** move an old server into Proxmox without installing it again.

## The old server

**legacy01** was a Debian machine in VMware Workstation with a small web page, "Old Warehouse System".

## What I did

1. Exported the machine from VMware and packed it into one `.ova` file.
2. Uploaded it to pve1 and used the **Import** button. Proxmox converted the disk from VMDK to qcow2.
3. Changed the virtual hardware to VirtIO, which is faster in Proxmox:

| | In VMware | In Proxmox |
|---|---|---|
| Disk controller | LSI Logic | VirtIO SCSI |
| Network card | e1000 | VirtIO |
| Disk format | VMDK | qcow2 |
| Network | NAT, DHCP | LAN (VLAN 10), 10.10.10.40 |
| Tools for the host | Open VM Tools | QEMU guest agent |

4. Fixed the network settings inside Debian, because the network card had a new name.
5. Kept the original in VMware until everything worked.

## Proof

| Before: VMware | After: Proxmox, through the firewall |
|---|---|
| ![Before](../../screenshots/07-migration/02-legacy01-page-before.png) | ![After](../../screenshots/07-migration/05-legacy01-page-after.png) |

**The import is finished**
![Import](../../screenshots/07-migration/03-import-ok.png)

<details>
<summary>More screenshots</summary>

**Network in VMware**
![Network before](../../screenshots/07-migration/01-legacy01-network-before.png)

**VirtIO hardware in Proxmox**
![Hardware](../../screenshots/07-migration/04-legacy01-virtio.png)

**The guest agent works and shows the address**
![Agent](../../screenshots/07-migration/06-legacy01-agent.png)

</details>

## What went wrong

- [VMware exported three files instead of one](../problems-solved.md#4-vmware-exported-three-files-instead-of-one)
- [Some services didn't start after a restart](../problems-solved.md#3-some-services-didnt-start-after-a-restart)
