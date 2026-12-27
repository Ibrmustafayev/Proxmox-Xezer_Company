# Configs

The settings behind the lab. There are no passwords, keys or tokens in this folder.

| Folder | What it is | Source |
|---|---|---|
| [`pve/`](pve/) | Storage, backup jobs, HA, firewall and network of the Proxmox cluster | Copied from pve1. The standard comment block in `interfaces` was removed. |
| [`pve/vzdump.conf`](pve/vzdump.conf) | The one line added on both nodes, with a comment that explains it | Added by hand during [a backup problem](../docs/problems-solved.md#1-the-backup-of-web01-failed) |
| [`fw01/`](fw01/) | All zones, rules and port forwards of the firewall | Output of `uci show firewall`, typed from screenshots |
| [`stor1/`](stor1/) | ZFS, NFS and the third cluster vote | The commands used during the build |
| [`dns01/`](dns01/) | Names of the internal servers | The file used during the build |
| [`files01/`](files01/) | The shared folder for employees | The block added to `smb.conf` |
| [`web01/`](web01/) | The company website | The page used during the build |

Where the files live on a Proxmox node:

| File here | Path on the node |
|---|---|
| `pve/storage.cfg` | `/etc/pve/storage.cfg` |
| `pve/jobs.cfg` | `/etc/pve/jobs.cfg` |
| `pve/ha-resources.cfg` | `/etc/pve/ha/resources.cfg` |
| `pve/firewall/*.fw` | `/etc/pve/firewall/` |
| `pve/interfaces.pve1` | `/etc/network/interfaces` |
| `pve/vzdump.conf` | `/etc/vzdump.conf` |

Everything in `/etc/pve` is shared by the whole cluster, so one copy is enough for both nodes.
