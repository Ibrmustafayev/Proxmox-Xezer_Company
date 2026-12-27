# 4. VLANs on one cable, not one cable per network

[Decisions](README.md)

**Situation:** LAN and DMZ must be separate, but guests of the same network can be on different nodes.

**Decision:** one VLAN-aware bridge on each node, with one cable between them. LAN is VLAN 10 and DMZ is VLAN 20.

**Result**

- A new network needs only a new VLAN number, not new hardware.
- It works like a trunk port on a real switch.
- One wrong tag puts a guest into the wrong network, so I [tested the separation](../build/03-network.md#proof) before using it.
