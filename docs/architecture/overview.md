# Overview

[Docs](../README.md) / Architecture / Overview

![Physical design](../../diagrams/physical.png)

## Machines

Everything runs in VMware Workstation on one Windows laptop with 8 GB of RAM.

| Machine | Role | Address | RAM | CPU | Disks |
|---|---|---|---|---|---|
| **pve1** | Proxmox node | 192.168.132.10 | 2.5 GB | 2 | 40 GB |
| **pve2** | Proxmox node | 192.168.132.11 | 1.75 GB | 2 | 40 GB |
| **stor1** | Storage and third cluster vote (Debian 13) | 192.168.132.12 | 1 GB | 1 | 16 GB + 2 × 30 GB |

pve1 and pve2 have two network cards. The first is for management and the Internet. The second is a private cable between them for LAN and DMZ traffic.

## Guests

| ID | Name | Type | Home node | Network | Address | Job |
|---|---|---|---|---|---|---|
| 100 | **fw01** | VM | pve1 | WAN, LAN, DMZ | 192.168.132.5, 10.10.10.1, 10.10.20.1 | Firewall, router, DHCP (OpenWrt) |
| 110 | **dns01** | Container | pve2 | LAN | 10.10.10.10 | Internal DNS (dnsmasq) |
| 120 | **files01** | Container | pve2 | LAN | 10.10.10.20 | Shared folder (Samba) |
| 130 | **mon01** | Container | pve2 | LAN | 10.10.10.30 | Monitoring (Uptime Kuma) |
| 140 | **legacy01** | VM | pve1 | LAN | 10.10.10.40 | Old server, moved from VMware |
| 150 | **client01** | Container | pve2 | LAN | DHCP | An employee's PC, used for tests |
| 210 | **web01** | Container | pve1 | DMZ | 10.10.20.10 | Company website (nginx) |

For most guests, the ID shows the place: the first digit is the zone (1 = LAN, 2 = DMZ), and the rest is the last part of the address. For example, 210 is DMZ `.10`. The firewall is in every zone and has the ID 100.

fw01 and web01 are protected by high availability (HA). If their node dies, the other node starts them.

## Software

| Software | Version |
|---|---|
| Proxmox VE | 9.3.1 |
| Debian (stor1, containers, legacy01) | 13 |
| OpenWrt (fw01) | 25.12.7 |
| Uptime Kuma (mon01) | 2 |

## Read next

- [Network](network.md)
- [Storage and backups](storage.md)
- [Security](security.md)
