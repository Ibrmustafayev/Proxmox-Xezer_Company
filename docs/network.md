# Network

[Docs](../README.md) / Architecture / Network

![Network design](../../diagrams/network.png)

## Networks

| Network | VLAN | Range | Who is in it |
|---|---|---|---|
| Management and WAN | none | 192.168.132.0/24 | pve1, pve2, stor1, the admin PC, the outside of fw01 |
| LAN | 10 | 10.10.10.0/24 | Employees and internal servers |
| DMZ | 20 | 10.10.20.0/24 | The public website |

## Bridges

Each Proxmox node has two bridges:

| Bridge | Network card | Used for |
|---|---|---|
| `vmbr0` | first | Management, storage traffic and the WAN side of fw01 |
| `vmbr1` | second, VLAN aware | LAN and DMZ. Each guest gets a VLAN tag, 10 or 20. |

Both VLANs share one cable between the nodes. A guest in VLAN 10 on pve1 can talk to a guest in VLAN 10 on pve2, but never directly to VLAN 20.

## Who may talk to whom

fw01 is the only way from one network to another.

| From | To | Allowed? |
|---|---|---|
| LAN | Internet | Yes |
| LAN | Website (web01) | Only port 80 |
| LAN | Management network | No |
| LAN | Login page of fw01 | No |
| mon01 | pve1, pve2, stor1 | Only ports 8006 and 2049, for health checks |
| DMZ | Internet | Yes, for updates |
| DMZ | LAN | No |
| DMZ | Management network | No |
| Outside | Website | Only port 80 |
| Admin PC | fw01, monitoring and legacy01 pages | Yes, only from 192.168.132.1 |

The full rule list is in [`configs/fw01/firewall.uci.txt`](../../configs/fw01/firewall.uci.txt).

> [!IMPORTANT]
> The order of the rules matters. `Allow-Monitoring` must be above `Block-LAN-to-Management`, because the firewall uses the first rule that matches.

## Names and addresses

- **DHCP:** fw01 gives addresses to the LAN. DHCP option 6 tells every PC to use dns01.
- **DNS:** dns01 answers names that end in `xezer.lan` and sends everything else to public DNS servers.
- **IPv6:** address and DNS announcements are turned off in the LAN. Otherwise, a PC could use the firewall for DNS over IPv6 and skip dns01.
