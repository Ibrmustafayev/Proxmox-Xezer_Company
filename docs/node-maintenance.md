# Maintenance on a node

[Docs](../README.md) / Runbooks / Node maintenance

**Use it when** a node needs updates or a restart. The example is pve1. The website was away for about 16 seconds in the test.

1. Open the web page of the **other** node: `https://192.168.132.11:8006`
2. Shut down guests that HA doesn't protect, for example legacy01.
3. Go to **Datacenter → HA**, select the line **lrm** of pve1, and click **Node Maintenance → Enable**.
4. Wait until fw01 and web01 run on pve2.
5. Install the updates on pve1 and restart it.
6. When pve1 is online again, click **Node Maintenance → Disable**.
7. Wait until both guests are back. HA moves them by itself.
8. Start the guests from step 2 again.

**Check:** the website opens, and all monitors are green.

> [!NOTE]
> Update both nodes soon after each other. Live migration to a node with an older version can fail.
