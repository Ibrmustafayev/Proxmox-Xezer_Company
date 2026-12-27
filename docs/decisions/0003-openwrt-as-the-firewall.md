# 3. OpenWrt as the firewall

[Decisions](README.md)

**Situation:** the company needs a firewall with zones, DHCP and a web page. pve1 has 2.5 GB of RAM for everything.

| Option | Why not |
|---|---|
| OPNsense or pfSense | Need more RAM than the lab has |
| Plain Linux with nftables | Works, but has no web page |

**Decision:** OpenWrt as a VM with 256 MB of RAM.

**Result**

- It's small and starts quickly. Its compressed backup is only about 13 MB.
- The ideas are the same as in bigger firewalls: zones, rules, port forwards.
- It has fewer enterprise features than OPNsense or pfSense.
