# Step 4: The company's services

[Previous: network](03-network.md) | [Docs](../README.md) / Build log / Step 4 | [Next: security](05-security.md)

**Goal:** everything a small company needs, as small as possible. Most services are containers with 256 MB of RAM.

| Guest | What I installed | Config |
|---|---|---|
| **web01** | nginx with a simple company page | [`index.html`](../../configs/web01/index.html) |
| **dns01** | dnsmasq for the names in `xezer.lan` | [`xezer.conf`](../../configs/dns01/xezer.conf) |
| **files01** | Samba with one shared folder, on its own 4 GB disk | [`smb-company-share.conf`](../../configs/files01/smb-company-share.conf) |
| **client01** | Only test tools. It's an employee's PC and gets its address by DHCP. | none |
| **mon01** | Uptime Kuma, as an app container (OCI image) | Set up in its web page |

## Good to know

- The documents on files01 are on a separate disk, and **Backup** had to be ticked for it.
- The employee account on files01 can open the shared folder, but can't log in to the server.
- App containers from OCI images are still a technology preview in Proxmox.

## Proof

**The website, opened from outside through the firewall**
![Website](../../screenshots/04-services/01-website.png)

**The employee's PC opens the shared folder by name. Proxmox and SSH on the web server are blocked.**
![client01](../../screenshots/04-services/06-client01-share-and-firewall.png)

**web01 can reach the Internet, but not Proxmox or the storage**
![web01](../../screenshots/04-services/02-web01-firewall-check.png)

**Monitoring.** The red part is from a wrong address in the monitor, not from a broken website.
![Monitoring](../../screenshots/04-services/10-monitoring-dashboard.png)

<details>
<summary>More screenshots</summary>

**DHCP tells every PC to use dns01**
![DHCP option](../../screenshots/04-services/03-dhcp-dns-option.png)

**IPv6 announcements are off in the LAN**
![IPv6](../../screenshots/04-services/11-lan-ipv6-off.png)

**files01 has a separate data disk with backup turned on**
![files01](../../screenshots/04-services/04-files01-disks.png)

**client01 got its address by DHCP**
![DHCP](../../screenshots/04-services/05-client01-dhcp.png)

**client01 opens the website by name**
![Website by name](../../screenshots/04-services/07-client01-website-by-name.png)

**The monitoring rule is above the block rule**
![Rules](../../screenshots/04-services/08-fw01-rules-monitoring.png)

**Port forwards**
![Port forwards](../../screenshots/04-services/09-port-forwards.png)

</details>

## What went wrong

[Working connections looked blocked](../problems-solved.md#6-working-connections-looked-blocked)
