# Step 5: Roles, 2FA and the Proxmox firewall

[Previous: services](04-services.md) | [Docs](../README.md) / Build log / Step 5 | [Next: backups and HA](06-backup-and-ha.md)

**Goal:** everyone gets only what their job needs.

## What I did

1. Created the pools `DMZ` and `LAN`, and gave each team a role in one pool.
2. Created a personal admin account, so `root` isn't used every day.
3. Turned on 2FA and recovery keys for the admin and for `root`.
4. Closed the login page of fw01 for the LAN.
5. Turned on the Proxmox firewall for files01 and dns01.

> [!TIP]
> Write the rules first and turn on the main switch of the Proxmox firewall last. If you lock yourself out, `pve-firewall stop` in the node's console helps.

## Proof

**The web developer sees only web01. The firewall and the LAN servers are hidden.**
![web1](../../screenshots/05-security/02-web1-view.png)

**SSH to the LAN servers is closed for employees. Their normal services still work.**

Before:
![Before](../../screenshots/05-security/07-before-guest-firewall.png)

After:
![After](../../screenshots/05-security/08-after-guest-firewall.png)

<details>
<summary>More screenshots</summary>

**Roles for each pool**
![Permissions](../../screenshots/05-security/01-permissions.png)

**The helpdesk sees only the LAN servers. "Migrate" and "Create" are grey.**
![help1](../../screenshots/05-security/03-help1-view.png)

**2FA and recovery keys for both admin accounts**
![Two factor list](../../screenshots/05-security/04-two-factor-list.png)

**The login asks for a code**
![Login](../../screenshots/05-security/05-login-2fa.png)

**Employees can't open the login page of fw01**
![Firewall page](../../screenshots/05-security/06-firewall-page-closed.png)

**The rule of files01**
![files01 rule](../../screenshots/05-security/09-files01-rule.png)

</details>
