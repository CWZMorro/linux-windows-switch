# 1. SAFETY CHECK: Unmount Windows drives
# If the Windows partition is mounted when you hibernate, the filesystem
# will corrupt. This line forcibly unmounts partitions on the standard NVMe.
# EDIT THIS: Change '/dev/nvme0n1*' to match your Windows drive if different.
sudo umount /dev/nvme0n1* 2>/dev/null

# 2. FIND WINDOWS BOOT ID
# Uses efibootmgr to find the hex code (e.g., 0009) for "Windows Boot Manager"
WIN_ID=$(efibootmgr | grep "Windows Boot Manager" | grep -oP 'Boot\K[0-9A-F]+')

if [ -z "$WIN_ID" ]; then
  echo "Error: Windows Boot Manager entry not found in UEFI."
  exit 1
fi

echo "Windows found at ID: $WIN_ID"
echo "Setting next boot target..."

# 3. SET NEXT BOOT FLAG
# This tells the motherboard to boot Windows ONE time only.
sudo efibootmgr --bootnext $WIN_ID

# 4. HIBERNATE
echo "Hibernating..."
systemctl hibernate
