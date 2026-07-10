#!/bin/bash
set -e

# Master Flawless Ventoy Persistence Cloner Script
# Updated with Dynamic /mnt Source Selection for the ISO File

echo "=========================================================="
echo "⚡ AUTOMATED NATIVE VENTOY PERSISTENCE WORKSPACE BUILDER ⚡"
echo "=========================================================="

# 1. Scan /mnt and let the user pick the ISO source location dynamically
echo "🔍 Scanning /mnt for mounted external drives..."
MOUNT_OPTIONS=($(ls -d /mnt/*/ 2>/dev/null || true))

if [ ${#MOUNT_OPTIONS[@]} -eq 0 ]; then
    echo "❌ Error: No mounted drives found inside /mnt!"
    echo "Please mount your source flash drive or external disk first (e.g., sudo mount /dev/sdc1 /mnt/source)"
    exit 1
fi

echo "Available source locations:"
for i in "${!MOUNT_OPTIONS[@]}"; do
    echo "  [$i] ${MOUNT_OPTIONS[$i]}"
done

read -p "Select the number matching your ISO source drive: " CHOICE_INDEX
SOURCE_MNT="${MOUNT_OPTIONS[$CHOICE_INDEX]}"

if [ -z "$SOURCE_MNT" ] || [ ! -d "$SOURCE_MNT" ]; then
    echo "❌ Error: Invalid selection!"
    exit 1
fi

# Verify the ISO actually exists on that external drive
if [ ! -f "${SOURCE_MNT}Lubuntu_Custom.iso" ]; then
    echo "❌ Error: Lubuntu_Custom.iso not found inside $SOURCE_MNT"
    echo "Please ensure the file is named exactly Lubuntu_Custom.iso on that drive."
    exit 1
fi

echo "✅ Source verified: ${SOURCE_MNT}Lubuntu_Custom.iso"
echo "----------------------------------------------------------"

# 2. Ask user for target drive safety verification
read -p "Enter target flash drive letter to format (e.g., sdb, sdc): " DRIVE_LETTER
TARGET_DEV="/dev/$DRIVE_LETTER"

if [ ! -b "$TARGET_DEV" ]; then
    echo "❌ Error: $TARGET_DEV is not a valid block device layout!"
    exit 1
fi

# 3. Ask user for desired persistence container sizing parameters
read -p "Enter desired persistence container size in MB (e.g., 10240 or 20480): " CONTAINER_SIZE

# 4. Locate tools folder
cd ~/Downloads/ventoy-1.1.16/ 2>/dev/null || { echo "❌ Error: Ventoy toolkit directory not found in ~/Downloads!"; exit 1; }

# 5. Wipe and install fresh factory signatures
echo "⏳ Step 1: Installing fresh factory Ventoy onto $TARGET_DEV..."
sudo umount ${TARGET_DEV}* 2>/dev/null || true
sudo bash Ventoy2Disk.sh -I $TARGET_DEV

# 6. Build clean workspace pathway mounts
echo "⏳ Step 2: Mounting primary storage partitions..."
MNT_PATH="/mnt/automated_ventoy_build"
sudo mkdir -p "$MNT_PATH"
sudo mount -t exfat -o rw,uid=1000 "${TARGET_DEV}1" "$MNT_PATH"

# 7. Stream ISO file dynamically from the chosen /mnt location
echo "⏳ Step 3: Copying Lubuntu_Custom.iso from $SOURCE_MNT..."
sudo cp "${SOURCE_MNT}Lubuntu_Custom.iso" "$MNT_PATH/"

# 8. Generate perfectly aligned container file with baked-in union configuration rules
echo "⏳ Step 4: Generating the automated $CONTAINER_SIZE MB persistence container..."
sudo mkdir -p "$MNT_PATH/ventoy"
sudo bash CreatePersistentImg.sh -s "$CONTAINER_SIZE" -t ext4 -l persistence -c persistence.conf -o "$MNT_PATH/ventoy/persistence.dat"

# 9. Write the clean, standard JSON map structure
echo "⏳ Step 5: Structuring flawless ventoy.json text parameters..."
sudo tee "$MNT_PATH/ventoy/ventoy.json" > /dev/null << 'EOF'
{
    "persistence": [
        {
            "image": "/Lubuntu_Custom.iso",
            "backend": "/ventoy/persistence.dat"
        }
    ],
    "control": [
        {
            "image": "/Lubuntu_Custom.iso",
            "append": "boot=live components persistence"
        }
    ]
}
EOF

# 10. Apply mandatory Windows line transitions and safely unmount
echo "⏳ Step 6: Forcing carriage return conversions and flushing changes..."
sudo sed -i 's/$/\r/' "$MNT_PATH/ventoy/ventoy.json"
sync
sudo umount "$MNT_PATH"
sudo rm -rf "$MNT_PATH"

echo "=========================================================="
echo "🎉 SUCCESS! Your high-speed persistent drive is finished! 🎉"
echo "=========================================================="
