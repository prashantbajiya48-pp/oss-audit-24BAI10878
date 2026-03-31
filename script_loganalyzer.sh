#!/bin/bash
# Script 4: Log File Analyzer
# Author: Prashant Bajiya | Course: Open Source Software
# Date: 29 March 2026
# Description: Analyzes log files with keyword search and retry logic

echo "============================================================"
echo "      LOG FILE ANALYZER"
echo "============================================================"
echo ""

# Check command line arguments
if [ $# -lt 1 ]; then
    echo "Usage: $0 <logfile> [keyword]"
    echo "Example: $0 /var/log/syslog ERROR"
    echo "Example: $0 /var/log/messages vlc"
    echo ""
    echo "Default keyword is 'ERROR' if not specified"
    exit 1
fi

LOGFILE=$1
KEYWORD=${2:-"ERROR"}           # Default to ERROR if no keyword provided
MAX_RETRIES=3                   # Maximum retry attempts for missing files
RETRY_COUNT=0
MATCH_COUNT=0
TOTAL_LINES=0

echo "Configuration:"
echo "  Log File:  $LOGFILE"
echo "  Keyword:   $KEYWORD"
echo "  Max Retry: $MAX_RETRIES"
echo ""

# Retry logic for file access (do-while style)
while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if [ -f "$LOGFILE" ]; then
        echo "✓ File found: $LOGFILE"
        break
    fi
    
    RETRY_COUNT=$((RETRY_COUNT + 1))
    
    if [ $RETRY_COUNT -lt $MAX_RETRIES ]; then
        echo "Attempt $RETRY_COUNT: File not found, retrying in 1 second..."
        sleep 1
    else
        echo "✗ Failed to access $LOGFILE after $MAX_RETRIES attempts"
        
        # Suggest alternatives for common log locations
        echo ""
        echo "Suggested alternatives:"
        echo "  /var/log/syslog"
        echo "  /var/log/messages"
        echo "  /var/log/auth.log"
        echo "  ~/.config/vlc/vlc-log.txt (if VLC logging enabled)"
        
        exit 1
    fi
done

echo "Analyzing file... (this may take a moment for large files)"
echo ""

# Verify read permissions
if [ ! -r "$LOGFILE" ]; then
    echo "✗ Error: Cannot read $LOGFILE (permission denied)"
    echo "Try running with sudo or checking file permissions"
    exit 1
fi

# Get total line count first
TOTAL_LINES=$(wc -l < "$LOGFILE")
echo "Total lines in file: $TOTAL_LINES"

# While-read loop to process file line by line
# IFS= prevents trimming leading/trailing whitespace
# -r prevents backslash interpretation
echo ""
echo "Searching for keyword: '$KEYWORD'"
echo "--------------------------------------------------------"

# Temporary file for matching lines
TEMP_MATCHES=$(mktemp)

while IFS= read -r LINE; do
    # Case-insensitive grep for keyword
    if echo "$LINE" | grep -qi "$KEYWORD"; then
        MATCH_COUNT=$((MATCH_COUNT + 1))
        # Save matching line to temp file for later display
        echo "$LINE" >> "$TEMP_MATCHES"
    fi
    
    # Progress indicator for large files (every 1000 lines)
    if [ $((TOTAL_LINES % 1000)) -eq 0 ] && [ $TOTAL_LINES -gt 1000 ]; then
        if [ $((MATCH_COUNT % 10)) -eq 0 ]; then
            echo -n "."
        fi
    fi
done < "$LOGFILE"

echo ""
echo "--------------------------------------------------------"
echo "ANALYSIS RESULTS"
echo "--------------------------------------------------------"
echo "Keyword searched:    $KEYWORD"
echo "Total lines scanned: $TOTAL_LINES"
echo "Matching lines:      $MATCH_COUNT"
echo "Match percentage:    $(awk "BEGIN {printf \"%.2f%%\", ($MATCH_COUNT/$TOTAL_LINES)*100}")"

if [ $MATCH_COUNT -eq 0 ]; then
    echo ""
    echo "No matches found. Try different keywords:"
    echo "  - ERROR"
    echo "  - WARNING"
    echo "  - FAIL"
    echo "  - vlc (for VLC-related entries in system logs)"
elif [ $MATCH_COUNT -gt 0 ]; then
    echo ""
    echo "Last 5 matching entries:"
    echo "------------------------"
    
    # Display last 5 matching lines using tail
    tail -5 "$TEMP_MATCHES" | while IFS= read -r MATCH_LINE; do
        # Truncate long lines for display
        if [ ${#MATCH_LINE} -gt 100 ]; then
            echo "${MATCH_LINE:0:97}..."
        else
            echo "$MATCH_LINE"
        fi
    done
    
    # If many matches, offer to show all
    if [ $MATCH_COUNT -gt 5 ]; then
        echo ""
        echo "($((MATCH_COUNT - 5)) more matches not shown)"
        read -p "Show all matches? (y/n): " SHOW_ALL
        if [ "$SHOW_ALL" == "y" ] || [ "$SHOW_ALL" == "Y" ]; then
            echo ""
            echo "All matching lines:"
            echo "-------------------"
            cat "$TEMP_MATCHES"
        fi
    fi
fi

# VLC-specific log analysis
echo ""
echo "============================================================"
echo "      VLC-SPECIFIC LOG INFORMATION"
echo "============================================================"
echo ""

VLC_USER_LOG="$HOME/.config/vlc/vlc-log.txt"
VLC_OLD_LOG="$HOME/.config/vlc/vlc-log.txt.old"

if [ -f "$VLC_USER_LOG" ]; then
    echo "✓ VLC log found: $VLC_USER_LOG"
    VLC_LOG_LINES=$(wc -l < "$VLC_USER_LOG")
    VLC_ERRORS=$(grep -ci "error" "$VLC_USER_LOG" 2>/dev/null || echo "0")
    echo "  Total entries: $VLC_LOG_LINES"
    echo "  Error entries: $VLC_ERRORS"
    
    if [ "$VLC_ERRORS" -gt 0 ]; then
        echo ""
        echo "Recent VLC errors:"
        grep -i "error" "$VLC_USER_LOG" | tail -3
    fi
else
    echo "ℹ VLC user log not found at default location"
    echo "  VLC creates this only if logging is enabled in preferences"
fi

if [ -f "$VLC_OLD_LOG" ]; then
    echo ""
    echo "ℹ Previous VLC log exists: vlc-log.txt.old"
fi

# Cleanup
rm -f "$TEMP_MATCHES"

echo ""
echo "============================================================"
echo "          Analysis Complete at $(date '+%H:%M:%S')"
echo "============================================================"
