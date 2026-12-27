# Step 3: VLANs and the firewall

[Previous: storage](02-storage.md) | [Docs](../README.md) / Build log / Step 3 | [Next: services](04-services.md)

**Goal:** separate the employees from the public website, with a firewall between them.

## What I did

1. Created the VLAN-aware bridge `vmbr1` on both nodes, on the second network card.
2. Tested it with two temporary containers, one on each node.
3. Imported the OpenWrt disk image as VM 100, **fw01**, with three network cards:

| Card | Zone | Bridge | VLAN |
|---|---|---|---|
| net0 | LAN | `vmbr1` | 10 |
| net1 | WAN | `vmbr0` | none |
| net2 | DMZ | `vmbr1` | 20 |

4. Gave fw01 its addresses, created the DMZ zone and wrote the rules.

The LAN card must be first. OpenWrt uses its first card as LAN and runs a DHCP server on it. With the WAN first, it would give out addresses in the management network.

## Proof

**The same VLAN on two nodes can talk. After moving one container to the other VLAN, it can't.**

| VLAN 10 to VLAN 10 | VLAN 10 to VLAN 20 |
|---|---|
| ![Ping works](../../screenshots/03-network/02-same-vlan-ping.png) | ![Ping blocked](../../screenshots/03-network/03-different-vlan-blocked.png) |

**The zones of fw01.** LAN and DMZ may go to the WAN. Everything else needs its own rule.
![Zones](../../screenshots/03-network/07-fw01-zones.png)

<details>
<summary>More screenshots</summary>

**Bridges on pve1**
![Bridges](../../screenshots/03-network/01-vmbr1.png)

**Hardware of fw01**
![Hardware](../../screenshots/03-network/04-fw01-hardware.png)

**First start of OpenWrt**
![First start](../../screenshots/03-network/05-fw01-first-boot.png)

**Interfaces**
![Interfaces](../../screenshots/03-network/06-fw01-interfaces.png)

**First version of the rules**
![Rules](../../screenshots/03-network/08-fw01-rules.png)

**Port forward for the website**
![Port forward](../../screenshots/03-network/09-fw01-port-forward.png)

</details>

## What went wrong

- [The first firewall rule had the wrong zone](../problems-solved.md#5-a-firewall-rule-had-the-wrong-zone)
- [The OpenWrt download was incomplete](../problems-solved.md#8-the-openwrt-download-was-incomplete)
