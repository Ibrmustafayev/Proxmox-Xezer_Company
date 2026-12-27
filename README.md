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

## Contents

- [What is this project?](#what-is-this-project)
- [The company and what it needs](#the-company-and-what-it-needs)
- [How it works](#how-it-works)
- [The servers](#the-servers)
- [Network and firewall](#network-and-firewall)
- [Storage and backups](#storage-and-backups)
- [High availability](#high-availability)
- [Security](#security)
- [Moving a server from VMware](#moving-a-server-from-vmware)
- [What I tested](#what-i-tested)
- [Problems I solved](#problems-i-solved)
- [Why I built it this way](#why-i-built-it-this-way)
- [Known limits](#known-limits)
- [How to build something similar](#how-to-build-something-similar)
- [Repository structure](#repository-structure)
- [What I learned](#what-i-learned)
- [Short dictionary](#short-dictionary)

## What is this project?

A company needs many servers: one for the website, one for shared files, one for monitoring, and so on. Buying a separate computer for each of them is expensive, and most of them would do nothing for most of the day.

**Proxmox VE** solves this. It's a free, open-source system that turns one physical computer into many virtual ones. Several Proxmox computers can also work together as a **cluster**. If one of them breaks, another one can take over its work.

In this project, I used Proxmox to build the IT of a small company from zero:

1. **I designed it:** the network, the servers and the rules between them.
2. **I built it:** two Proxmox servers, one storage server and seven virtual machines and containers.
3. **I broke it on purpose:** I cut the power of a server, deleted a document and switched off the storage.
4. **I measured and wrote down what happened,** including the parts that didn't work the first time.

Everything runs on one laptop with 8 GB of RAM. That was the biggest limit of the project, and it explains many of my choices.

**The main results:**

- When a node lost power, the website came back on the other one by itself, after about **3 min 40 s**.
- During a planned restart, the website was away for only about **16 s**.
- A deleted document was restored without losing newer files.
- With the storage server switched off, I restored the website from a second backup copy.
- The website server can't reach the employees' network, Proxmox or the storage.

## The company and what it needs

Xezer Logistics moves cargo across the Caspian Sea. It has a few employees, a public website and one old server that nobody wants to install again.

| The company needs | What I built |
|---|---|
| A website that customers can always open | A web server that starts on another node if its own node dies |
| A shared folder for documents | A file server that only employees can use |
| Protection from the Internet | A firewall, and a separate network for the public website |
| Documents that don't get lost | Daily backups, and a weekly copy in a second place |
| Someone who notices problems | Monitoring that checks the important services every minute |
| Different rights for different people | Roles for the admin, the web developer and the helpdesk |
| Its old server, without a new installation | A move from VMware to Proxmox |

## How it works

There are three machines. In a real company, they would be three physical servers. Here, they are virtual machines in VMware Workstation.

![Physical design](diagrams/physical.png)

| Machine | Job | RAM | Disks |
|---|---|---|---|
| **pve1** | Proxmox node. Runs the firewall, the website and the old server. | 2.5 GB | 40 GB |
| **pve2** | Proxmox node. Runs DNS, files, monitoring and the test PC. | 1.75 GB | 40 GB |
| **stor1** | Storage server. Keeps the disks of all guests and the daily backups. | 1 GB | 16 GB + 2 × 30 GB |

**pve1 and pve2 do the work, and stor1 keeps the data.** Because the disks aren't inside pve1 or pve2, a server can start on either node. This is the most important idea of the design.

**Why does stor1 also vote?** A cluster makes decisions by majority. With two votes, one dead node leaves 1 of 2, which isn't a majority, so the cluster stops making changes. stor1 gives a third vote. If one node dies, 2 of 3 are left and work continues.

More: [Architecture overview](docs/architecture/overview.md) and [Step 1: the cluster](docs/build/01-cluster.md)

## The servers

Proxmox can run two kinds of guests. A **virtual machine (VM)** is a complete computer with its own operating system. A **container** shares the core of the host's system, so it needs much less memory. I used containers wherever I could.

| ID | Name | Type | Zone | Address | RAM | What it does |
|---|---|---|---|---|---|---|
| 100 | **fw01** | VM | All | 10.10.10.1, 10.10.20.1 | 256&nbsp;MB | Firewall and router (OpenWrt). Also gives addresses to the employees' PCs. |
| 110 | **dns01** | Container | LAN | 10.10.10.10 | 256&nbsp;MB | Internal phone book (dnsmasq). It turns `files01.xezer.lan` into an address. |
| 120 | **files01** | Container | LAN | 10.10.10.20 | 256&nbsp;MB | Shared folder for documents (Samba) |
| 130 | **mon01** | Container | LAN | 10.10.10.30 | 384&nbsp;MB | Monitoring page (Uptime Kuma) |
| 140 | **legacy01** | VM | LAN | 10.10.10.40 | 512&nbsp;MB | The old server, moved from VMware |
| 150 | **client01** | Container | LAN | From DHCP | 256&nbsp;MB | An employee's PC, used for tests |
| 210 | **web01** | Container | DMZ | 10.10.20.10 | 256&nbsp;MB | Company website (nginx) |

Together, these seven guests have about 2.1 GB of RAM.

| The company website | The monitoring page |
|---|---|
| ![Website](screenshots/04-services/01-website.png) | ![Monitoring](screenshots/04-services/10-monitoring-dashboard.png) |

More: [Step 4: the services](docs/build/04-services.md)

## Network and firewall

![Network design](diagrams/network.png)

The company has two separate networks:

- **LAN:** employees and internal servers. Outsiders can't enter.
- **DMZ:** only the website. Outsiders must be able to reach it, so it's the most likely target of an attack. That's why it's kept away from everything else.

Both networks use the same cable between pve1 and pve2, but each has its own **VLAN** number. It's like two colors of traffic on one road: a guest sees only its own color. The only way from one network to the other is through **fw01**.

**What happens when a visitor opens the website:**

```mermaid
sequenceDiagram
    participant V as Visitor
    participant F as fw01 (firewall)
    participant W as web01 (DMZ)
    V->>F: Open the website, port 80
    F->>F: Is this port allowed? Yes
    F->>W: Send the request to the DMZ
    W-->>F: Company page
    F-->>V: Company page
```

**Who may talk to whom:**

| From | To | Allowed? |
|---|---|---|
| Outside | Website | Yes, only port 80 |
| Outside | LAN | No. Only the admin PC can open two internal pages. |
| Employees | Internet and website | Yes |
| Employees | Proxmox and storage | No |
| Website | Internet | Yes, for updates |
| Website | Employees, Proxmox, storage | No |

"Outside" means the network of my laptop. The website isn't published on the real Internet.

More: [Network design](docs/architecture/network.md), [Step 3: VLANs and the firewall](docs/build/03-network.md) and the [full rule list](configs/fw01/firewall.uci.txt)

## Storage and backups

**Storage.** stor1 writes everything to two disks at the same time (a ZFS mirror). If one disk dies, the other still has all the data. pve1 and pve2 use this storage over the network with NFS, and no other machine is allowed to.

**Backups.** A mirror doesn't help if somebody deletes a file, because the file disappears from both disks. So there are also two backup jobs:

| Job | When | What | Where | Keeps |
|---|---|---|---|---|
| **Daily** | Every day, 21:00 | All guests except the test PC | stor1 | 2 newest |
| **Safety copy** | Sunday, 20:00 | Firewall, files and website | Own disks of pve1 and pve2 | 1 newest |

**Why two jobs?** The daily backups are on stor1, together with the original disks. If stor1 is lost, both are gone. The safety copy is the answer to that.

More: [Storage and backups](docs/architecture/storage.md), [Step 2: storage](docs/build/02-storage.md) and [Step 6: backups](docs/build/06-backup-and-ha.md)

## High availability

High availability (HA) means that a server comes back by itself, without an admin. I turned it on for the firewall and the website, because customers notice immediately when these two are down.

To test it, I cut the power of pve1 while a small script asked the website for an answer again and again:

| Time | What happened |
|---|---|
| 16:55:45 | Last sign of life from pve1 |
| 16:58:03 | The cluster starts web01 on pve2, and fw01 one second later |
| 16:59:26 | The website answers again |

The cluster waits for about two minutes on purpose. It must be sure that pve1 is really dead. Otherwise, the same server could run twice and damage its own disk.

![Both guests run on pve2 after the crash](screenshots/06-backup-ha/06-ha-on-pve2.png)

If the restart is **planned**, the servers can move before the node goes down. Then the website was away for only about 16 seconds.

More: [Step 6: backups and HA](docs/build/06-backup-and-ha.md) and [Step 8: failure tests](docs/build/08-failure-tests.md)

## Security

One lock isn't enough, so there are several layers:

| Layer | What it does |
|---|---|
| **Firewall between the networks** | A hacked website can't reach the employees, Proxmox or the storage |
| **Firewall around the servers** | An employee's PC can use the shared folder and DNS, but can't open SSH on those servers |
| **Roles** | The web developer sees only web01. The helpdesk can start and stop the LAN servers, but can't change their hardware. |
| **2FA** | Admin accounts need a password and a code from a phone |
| **Storage rules** | Only pve1 and pve2 may use the storage |

The screenshot shows what the web developer sees after login. The firewall and all other servers are hidden.

![The web developer sees only web01](screenshots/05-security/02-web1-view.png)

More: [Security design](docs/architecture/security.md) and [Step 5: security](docs/build/05-security.md)

## Moving a server from VMware

The old server **legacy01** ran in VMware. I moved it to Proxmox without installing it again:

1. Exported the whole machine from VMware into one file.
2. Imported the file into Proxmox, which converted the disk to its own format.
3. Changed the virtual hardware to VirtIO, which is faster in Proxmox.
4. Repaired the network settings, because the network card had a new name.
5. Checked that the same page opens, and kept the original until then.

| Before: VMware | After: Proxmox |
|---|---|
| ![Before](screenshots/07-migration/02-legacy01-page-before.png) | ![After](screenshots/07-migration/05-legacy01-page-after.png) |

More: [Step 7: the migration](docs/build/07-vmware-migration.md)

## What I tested

| What happened | What the system did |
|---|---|
| One node was switched off | The cluster kept 2 of 3 votes and continued to work |
| A node lost power | The website came back on the other node by itself, after about **3 min 40 s** |
| A node needed a planned restart | The website was away for about **16 s** |
| An employee deleted a document | It was restored, and newer files stayed |
| The storage server was switched off | The cluster kept working, and I restored the website from the safety copy |
| The website server tried to reach the internal servers | The firewall blocked it |
| An employee's PC tried to open Proxmox | The firewall blocked it |

How I measured this, with a screenshot for each test: [Test results](docs/test-results.md)

## Problems I solved

Not everything worked the first time. These three problems taught me the most:

- **A backup failed.** Proxmox copied the files of web01 to a temporary folder on the network storage, which couldn't store special Linux permissions. I moved the temporary folder to the node's own disk.
- **A restored server couldn't be reached.** The copy had the same MAC address as the original, so two machines in one network had the same identity. I gave the copy a new one.
- **Monitoring was dead after a restart.** Most likely, three containers stayed off because nobody had told them to start automatically. Now they start in the right order.

All eight, each with the symptom, cause, fix and lesson: [Problems I solved](docs/problems-solved.md)

## Why I built it this way

| Question | Short answer |
|---|---|
| Why two nodes and not three? | The laptop has only 8 GB of RAM. A third vote is enough, and it needs almost no memory. |
| Why ZFS and NFS and not Ceph? | Ceph needs at least three nodes and much more RAM. |
| Why OpenWrt and not pfSense or OPNsense? | It works with 256 MB of RAM and has the same basic ideas: zones, rules and port forwards. |
| Why containers? | They need much less memory. I used VMs only for the firewall and the old server. |

Each choice also has a price. The details are in [Decisions](docs/decisions/README.md).

## Known limits

This is a lab, and I know its weak points:

- **stor1 is a single point of failure.** If it dies, all servers lose their disks until it's repaired or restored.
- **All backups are on one laptop.** A real company also needs a copy in another building.
- **Monitoring depends on the storage.** It partly missed the storage failure, because its own disk was there.
- **The website has no HTTPS.**
- **Not every restore was tested.** I restored a document and the website, but not the firewall.

The full list, with what I would do in a real company: [Known limits](docs/known-limits.md)

## How to build something similar

This isn't a script that installs everything with one click. It's a build log that you can follow, and most of the work was done in the Proxmox web page.

**You need:** a computer with virtualization support, at least 8 GB of RAM (16 GB is much more comfortable), about 100 GB of free disk space, and VMware Workstation or a similar program.

| Step | What you build |
|---|---|
| [1. Cluster](docs/build/01-cluster.md) | Two Proxmox nodes and a third vote |
| [2. Storage](docs/build/02-storage.md) | A ZFS mirror, shared with both nodes |
| [3. Network](docs/build/03-network.md) | Two VLANs and a firewall |
| [4. Services](docs/build/04-services.md) | Website, DNS, files, test PC, monitoring |
| [5. Security](docs/build/05-security.md) | Roles, 2FA and server firewalls |
| [6. Backups and HA](docs/build/06-backup-and-ha.md) | Two backup jobs and automatic recovery |
| [7. Migration](docs/build/07-vmware-migration.md) | A server moved from VMware |
| [8. Failure tests](docs/build/08-failure-tests.md) | Planned maintenance and storage failure |

The settings are in [`configs`](configs/README.md). Passwords aren't included, so you choose your own. For daily work, there are [runbooks](docs/README.md#runbooks-how-to-operate-it): how to start and stop the lab, maintain a node, restore a file, and react when the storage is down.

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

## What I learned

- **High availability isn't a backup.** It brings a server back, but not a deleted file.
- **A backup is only real after a restore.** My first backup job failed, and I noticed only because I read the log.
- **A firewall rule must be tested, not only read.** One of my rules looked right and was wrong.
- **Monitoring must not depend on what it watches.** Mine partly missed the storage failure.
- **A system isn't finished until it survives a restart.** Everything worked, until I switched the lab off and on.

## Short dictionary

| Word | Simple meaning |
|---|---|
| **Node** | One Proxmox server in the cluster |
| **Guest** | A virtual machine or container that runs on a node |
| **Quorum** | The majority of votes that a cluster needs to work |
| **QDevice** | A small helper that gives the cluster one more vote |
| **LAN** | The internal network of the company |
| **DMZ** | A separate network for servers that outsiders may reach |
| **VLAN** | A way to run several separate networks on one cable |
| **DHCP** | Gives addresses to computers automatically |
| **DNS** | Turns names into addresses |
| **ZFS mirror** | Two disks with the same data |
| **NFS** | Lets servers use a folder on another server over the network |
| **HA** | High availability: a server comes back by itself after a failure |
| **2FA** | Login with a password and a second proof, such as a code from a phone |

## License

[MIT](LICENSE). You may use and change anything here.
