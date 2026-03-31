#!/bin/bash
# Script 3: Disk and Permission Auditor
# Author: Prashant Bajiya | Course: Open Source Software
# Date: 29 March 2026
# Description: Audits directory permissions and disk usage

echo "============================================================"
echo "      DISK AND PERMISSION AUDITOR"
echo "============================================================"
echo ""

# Array of critical system directories to audit
SYSTEM_DIRS=("/etc" "/var/log" "/usr/bin" "/home" "/opt" "/tmp" "/var/lib")

echo "SYSTEM DIRECTORY AUDIT"
echo "----------------------"
echo "Auditing ${#SYSTEM_DIRS[@]} critical system directories..."
echo ""

# Counter for existing vs missing directories
EXISTING_COUNT=0
MISSING_COUNT=0

# For loop through system directories
for DIR in "${SYSTEM_DIRS[@]}"; do
    echo "Checking: $DIR"
    
    # Check if directory exists
    if [ -d "$DIR" ]; then
        EXISTING_COUNT=$((EXISTING_COUNT + 1))
        
        # Get permissions, owner, and group using ls and awk
        # Format: drwxr-xr-x root root
        LS_OUTPUT=$(ls -ld "$DIR")
        PERMISSIONS=$(echo "$LS_OUTPUT" | awk '{print $1}')
        OWNER=$(echo "$LS_OUTPUT" | awk '{print $3}')
        GROUP=$(echo "$LS_OUTPUT" | awk '{print $4}')
        
        # Get human-readable size using du
        # Suppressing errors for directories with restricted access
        SIZE=$(du -sh "$DIR" 2>/dev/null | cut -f1)
        if [ -z "$SIZE" ]; then
            SIZE="ACCESS DENIED"
        fi
        
        # Display formatted information
        echo "  Status:      EXISTS"
        echo "  Permissions: $PERMISSIONS"
        echo "  Owner:       $OWNER"
        echo "  Group:       $GROUP"
        echo "  Size:        $SIZE"
        
        # Security analysis of permissions
        # Check if world-writable (dangerous for system dirs)
        if [[ "$PERMISSIONS" == *"w"* ]] && [[ "$PERMISSIONS" == "d?????w???" ]]; then
            echo "  ⚠ WARNING: Directory is world-writable!"
        fi
        
        # Check ownership
        if [ "$OWNER" == "root" ]; then
            echo "  ✓ Secure: Owned by root"
        else
            echo "  ℹ Note: Owned by $OWNER (non-root)"
        fi
        
    else
        MISSING_COUNT=$((MISSING_COUNT + 1))
        echo "  Status:      ✗ DOES NOT EXIST"
    fi
    
    echo "--------------------------------------------------------"
done

echo ""
echo "SUMMARY: $EXISTING_COUNT directories exist, $MISSING_COUNT missing"
echo ""

# VLC-Specific Section
echo "============================================================"
echo "      VLC MEDIA PLAYER SPECIFIC AUDIT"
echo "============================================================"
echo ""

# VLC directories to check
VLC_SYSTEM_DIR="/usr/share/vlc"
VLC_LIB_DIR="/usr/lib/vlc"
VLC_BIN_DIR="/usr/bin/vlc"
VLC_CONFIG_DIR="$HOME/.config/vlc"
VLC_CACHE_DIR="$HOME/.cache/vlc"

VLC_DIRS=("$VLC_SYSTEM_DIR" "$VLC_LIB_DIR" "$VLC_BIN_DIR" "$VLC_CONFIG_DIR" "$VLC_CACHE_DIR")

echo "Checking VLC installation directories..."
echo ""

for DIR in "${VLC_DIRS[@]}"; do
    # Expand home directory if needed
    EVAL_DIR=$(eval echo "$DIR")
    
    echo "Path: $EVAL_DIR"
    
    if [ -e "$EVAL_DIR" ]; then
        if [ -d "$EVAL_DIR" ]; then
            # It's a directory
            LS_OUT=$(ls -ld "$EVAL_DIR" 2>/dev/null)
            if [ $? -eq 0 ]; then
                PERMS=$(echo "$LS_OUT" | awk '{print $1}')
                OWNER=$(echo "$LS_OUT" | awk '{print $3}')
                SIZE=$(du -sh "$EVAL_DIR" 2>/dev/null | cut -f1)
                
                echo "  Type:   Directory"
                echo "  Perms:  $PERMS"
                echo "  Owner:  $OWNER"
                echo "  Size:   $SIZE"
                
                # VLC-specific security notes
                if [[ "$EVAL_DIR" == "$HOME"* ]]; then
                    echo "  Note:   User configuration (properly user-owned)"
                else
                    echo "  Note:   System installation (should be root-owned)"
                fi
            else
                echo "  Status: EXISTS (permission denied for details)"
            fi
            
        elif [ -f "$EVAL_DIR" ]; then
            # It's a file (like the binary)
            LS_OUT=$(ls -l "$EVAL_DIR" 2>/dev/null)
            PERMS=$(echo "$LS_OUT" | awk '{print $1}')
            OWNER=$(echo "$LS_OUT" | awk '{print $3}')
            SIZE=$(du -h "$EVAL_DIR" 2>/dev/null | cut -f1)
            
            echo "  Type:   File (executable)"
            echo "  Perms:  $PERMS"
            echo "  Owner:  $OWNER"
            echo "  Size:   $SIZE"
            
            # Check if executable
            if [ -x "$EVAL_DIR" ]; then
                echo "  ✓ Executable bit set"
            fi
        fi
    else
        echo "  Status: NOT FOUND"
        
        # Provide context for missing directories
        case "$EVAL_DIR" in
            *".config/vlc"*)
                echo "  Info:   Will be created on first VLC run"
                ;;
            *".cache/vlc"*)
                echo "  Info:   Will be created on first VLC run"
                ;;
            *)
                echo "  Info:   VLC may not be fully installed"
                ;;
        esac
    fi
    
    echo "--------------------------------------------------------"
done

echo ""
echo "SECURITY ANALYSIS"
echo "-----------------"
echo "VLC runs as the logged-in user (not a system service),"
echo "which is a security best practice for media players."
echo "Unlike server software (Apache, MySQL), VLC doesn't"
echo "require root privileges, limiting potential damage"
echo "from parser vulnerabilities in media files."
echo ""

echo "============================================================"
echo "          End of Disk and Permission Audit"
echo "============================================================"
