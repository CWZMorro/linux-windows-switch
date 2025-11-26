# Calculates the UUID and physical offset for hibernation.

SWAPFILE="/swapfile"

# Check if swapfile exists
if [ ! -f "$SWAPFILE" ]; then
  echo "Error: $SWAPFILE does not exist."
  echo "Please complete Step 1 (Create Swapfile) first."
  exit 1
fi

echo "Calculating hibernation parameters..."

# 1. Get UUID of the partition holding the swapfile
UUID=$(findmnt -no UUID -T "$SWAPFILE")

# 2. Get the physical offset of the file's first block
# 'filefrag -v' lists extents.
# 'awk' grabs the physical offset column from the first extent row.
OFFSET=$(sudo filefrag -v "$SWAPFILE" | awk 'NR==4 {print $4}' | tr -d .)

if [ -z "$UUID" ] || [ -z "$OFFSET" ]; then
  echo "Error: Failed to calculate parameters."
  exit 1
fi

echo "resume=UUID=$UUID resume_offset=$OFFSET"
