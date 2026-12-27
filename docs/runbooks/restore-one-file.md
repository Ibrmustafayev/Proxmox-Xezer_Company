# Restore one file

[Docs](../README.md) / Runbooks / Restore one file

**Use it when** somebody deleted or damaged a document on files01. The real server keeps running, and newer files aren't lost.

1. Go to **nfs-backup → Backups**, select the newest backup of `120`, and click **Restore**:

   | Setting | Value |
   |---|---|
   | CT | `121` |
   | Storage | `nfs-vms` |
   | Unique | ticked, so the copy gets a new MAC address |
   | Start after restore | not ticked |

2. Change the address of `121` to `10.10.10.21/24`, then start it.
3. In the console of **files01**, get the file from the copy and put it back:

   ```bash
   smbclient //10.10.10.21/company -U employee1 -c 'get contract.txt /tmp/contract.txt'
   smbclient //localhost/company -U employee1 -c 'put /tmp/contract.txt contract.txt; ls'
   ```

4. Check that the file is in the list.
5. Stop and remove `121`.

> [!WARNING]
> Check the number twice before you remove the copy. `120` is the real server.
