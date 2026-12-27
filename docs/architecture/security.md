# Security

[Docs](../README.md) / Architecture / Security

There are several layers, so one mistake doesn't open everything.

| Layer | What it does |
|---|---|
| **fw01** | Controls traffic between the Internet, LAN and DMZ |
| **Proxmox firewall** | Controls traffic inside the LAN, which fw01 never sees |
| **Roles** | Each team can see and use only its own guests |
| **2FA** | Admin accounts need a password and a code from a phone |
| **NFS rules** | Only pve1 and pve2 may use the storage |

## Between the networks

The website is the only service that outsiders can open, so it's in its own network, the DMZ. If someone takes control of web01, the rules stop them from reaching the employees, the Proxmox nodes and the storage server.

[Screenshot: web01 can reach the Internet, but not Proxmox or the storage](../../screenshots/04-services/02-web01-firewall-check.png)

## Inside the LAN

Traffic between two machines in the same network doesn't pass through fw01. The Proxmox firewall protects the servers there:

| Server | Employees may use | Everything else |
|---|---|---|
| files01 | Port 445 (shared folder) | Dropped |
| dns01 | Port 53 (DNS) | Dropped |

## Who may do what

| Group | Role | Where | Meaning |
|---|---|---|---|
| `admins` | Administrator | Whole cluster | Daily admin work, instead of using `root` |
| `web-team` | PVEVMAdmin | Pool `DMZ` | Full control, but only of web01 |
| `helpdesk` | PVEVMUser | Pool `LAN` | Start, stop and console. No hardware changes. |

fw01 isn't in any pool, so neither team can see it.

## What was not done

This is a lab, so some things are missing. They're listed in [Known limits](../known-limits.md).
