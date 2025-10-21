set -xe

FS=xfs
DEV=/dev/vdc
MNT=/mnt/test
FSX_PATH=/home/ojas/workspace/xfstests-dev/ltp/fsx

prep()
{
	sudo umount $MNT || true

	if [[ $FS == "xfs" ]]
	then
		sudo mkfs.xfs -f $DEV
	elif [[ $FS == "ext4" ]]
	then
		sudo mkfs.ext4 -F -O bigalloc -C 32768 $DEV
	else
		echo "Unknown FS: $FS"
		exit 1
	fi
		
	sudo mount $DEV $MNT
	sudo rm -f $MNT/junk 
}

prep

sudo $FSX_PATH -N 10000 -o 8192 -l 500000 -r 4096 -t 512 -w 512 -Z -FKuHzI -g B --replay-ops zorro.min.fsxops3 $MNT/junk || true


# Here you will notice the corruption occurs at 0x1e800. Everything before it is 0 in the
# pread output.
sudo xfs_io \
-c "fiemap -v" \
-c "copy_range -s 0xd000 -d 0x1d800 -l 0x1000 $MNT/junk" \
-c "pread -v 0x1e7f0 0x20" \
-c "fiemap -v" \
$MNT/junk

# If we use the below command (same as above but with a read before copy range) 
# We no longer see the corruption.

# sudo xfs_io \
# -c "fiemap -v" \
# -c "pread -v 0x1e7ff 0x10" \
# -c "copy_range -s 0xd000 -d 0x1d800 -l 0x1000 $MNT/junk" \
# -c "pread -v 0x1e7ff 0x10" \
# -c "fiemap -v" \
# $MNT/junk

