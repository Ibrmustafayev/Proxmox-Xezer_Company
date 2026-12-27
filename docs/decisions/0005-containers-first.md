# 5. Containers first, VMs only when needed

[Decisions](README.md)

**Situation:** seven guests must fit into about 4 GB of RAM together with Proxmox itself.

**Decision:** use a container, unless there's a reason for a VM.

| Guest | Type | Reason |
|---|---|---|
| fw01 | VM | OpenWrt has its own kernel, and a firewall should be well separated |
| legacy01 | VM | It was moved as a complete machine |
| All others | Container | Normal Linux services |

**Result**

- Each service gets only 256 to 384 MB.
- Containers can't move live. They restart on the other node, so the website is away for a few seconds during planned maintenance.
- Containers share the kernel of the node, so they're less separated than VMs.
