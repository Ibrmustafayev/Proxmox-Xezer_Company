<div align="center">

# Xezer Logistics on Proxmox VE

**The complete IT of a small company, built on one laptop: a cluster, a firewall, company services, backups and automatic recovery.**

![Proxmox VE 9.3](docs/assets/badges/proxmox.svg)
![Debian 13](docs/assets/badges/debian.svg)
![OpenWrt 25.12](docs/assets/badges/openwrt.svg)
![Storage ZFS + NFS](docs/assets/badges/storage.svg)

[Architecture](docs/architecture/overview.md) •
[Build log](docs/README.md#build-log-how-it-was-built) •
[Test results](docs/test-results.md) •
[Problems I solved](docs/problems-solved.md) •
[Configs](configs/README.md)

</div>

> Xezer Logistics is a fictional company. This is a home lab that I built to learn Proxmox.

## About the project

I wanted to learn Proxmox by building something real, not only by following separate exercises. So I designed a small company, built its servers from zero, and then broke them on purpose to see what happens.

The biggest limit was the hardware: a laptop with 8 GB of RAM. That's why every service is as small as possible.

![Network design](diagrams/network.png)

## Results

| What happened | What the system did |
|---|---|
| A server lost power | The website came back on the other server by itself, after about **3 min 40 s** |
| A server needed a planned restart | The website was away for about **16 s** |
| An employee deleted a document | It was restored, and newer files stayed |
| The storage server was switched off | The cluster kept working, and the website was restored from a second copy |
| The website server tried to reach the internal servers | The firewall blocked it |

How it was measured, with screenshots: [Test results](docs/test-results.md)

## What's inside

| Area | Solution |
|---|---|
| **Cluster** | Two Proxmox nodes and a QDevice as the third vote |
| **Storage** | ZFS mirror on a separate Debian server, shared over NFS |
| **Network** | LAN and DMZ as VLANs, with an OpenWrt firewall between them |
| **Services** | Website, DNS, shared folder, monitoring |
| **Security** | Roles for each team, 2FA, and a second firewall around the servers |
| **Backups** | Daily on the storage server, weekly on the nodes |
| **High availability** | The firewall and the website start on the other node after a crash |
| **Migration** | A server moved from VMware to Proxmox |

<details>
<summary><b>Physical design: which machine runs what</b></summary>

![Physical design](diagrams/physical.png)

</details>

## Where to start

| If you want to | Read |
|---|---|
| Understand the design | [Architecture overview](docs/architecture/overview.md) |
| See how it was built, step by step | [Build log](docs/README.md#build-log-how-it-was-built) |
| Know why I chose something | [Decisions](docs/decisions/README.md) |
| See real errors and their fixes | [Problems I solved](docs/problems-solved.md) |
| Operate the lab | [Runbooks](docs/README.md#runbooks-how-to-operate-it) |

## Repository structure

```text
.
├── configs/          Real settings: Proxmox, firewall, storage, DNS, Samba
├── diagrams/         Network and physical design (PNG and draw.io)
├── docs/
│   ├── architecture/ What was built
│   ├── build/        How it was built, in 8 steps
│   ├── decisions/    Why it was built this way
│   └── runbooks/     How to operate and repair it
├── screenshots/      Proof for every step
└── scripts/          Port check and outage timer
```

## Known limits

The storage server is a single point of failure, there is no backup outside the laptop, and the website has no HTTPS. The full list, with what I would do in a real company, is in [Known limits](docs/known-limits.md).

## What I learned

- **High availability isn't a backup.** It brings a server back, but not a deleted file.
- **A backup is only real after a restore.** My first backup job failed, and I noticed only because I read the log.
- **A firewall rule must be tested, not only read.** One of my rules looked right and was wrong.
- **Monitoring must not depend on what it watches.** Mine partly missed the storage failure.
