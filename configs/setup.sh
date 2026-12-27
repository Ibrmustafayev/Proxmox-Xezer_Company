#!/bin/bash
# stor1: the commands used to build the storage server (Debian 13, run as root).
# This is a record of the build, not a script to run blindly:
# "zpool create" uses sdb and sdc and destroys the data on them.
set -e

# 1. ZFS isn't included in Debian's main repository, so "contrib" is needed.
sed -i '/^deb/ s/ main/ main contrib/' /etc/apt/sources.list
apt update
apt install linux-headers-amd64 zfs-dkms zfsutils-linux

# 2. Limit the ZFS read cache (ARC) to 256 MiB, because stor1 has only 1 GB of RAM.
echo "options zfs zfs_arc_max=268435456" > /etc/modprobe.d/zfs.conf

# 3. One mirror from two 30 GB disks.
zpool create -o ashift=12 -O compression=lz4 -O atime=off tank mirror sdb sdc

# 4. One dataset for each job. Backups can't fill the whole pool.
zfs create tank/vmdisks
zfs create -o quota=12G tank/backup
zfs create tank/iso

# 5. Share all three datasets, but only with the two Proxmox nodes.
apt install nfs-kernel-server
zfs set sharenfs="rw=192.168.132.10:192.168.132.11,no_root_squash" tank

# 6. The third cluster vote.
apt install corosync-qnetd
