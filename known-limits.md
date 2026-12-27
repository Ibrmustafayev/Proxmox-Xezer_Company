# Known limits

[Docs](README.md) / Known limits

This is a lab on one laptop. These are the weak points I know about, and what I would do in a real company.

| Limit | What it means | In a real company |
|---|---|---|
| **stor1 is a single point of failure** | HA can't help if the shared storage is gone | Storage with two controllers, or Ceph on three or more nodes |
| **stor1 also holds the third vote** | If stor1 and one node fail together, the cluster stops | The third vote on a separate machine |
| **Monitoring depends on stor1** | mon01's disk is on stor1. In the storage test, about 8 minutes of outage show only one red bar, so mon01 probably froze too. | Monitoring on separate hardware |
| **No copy outside the building** | All backups are on the same laptop | One more copy at another location |
| **WAN and management share a network** | Only firewall rules separate them | A separate management network |
| **Internal services aren't in HA** | dns01, files01 and mon01 stay down while pve2 is down | HA for them too, with enough RAM on both nodes |
| **The website has no HTTPS** | Traffic can be read on the way | A domain and a certificate |
| **Not every restore was tested** | One document and web01 were restored. fw01 wasn't. | Regular restore tests for every guest |
| **No central accounts** | Users exist separately in Proxmox and Samba | Active Directory |
| **Nested virtualization** | Speeds measured here say nothing about real servers | Physical servers |
