#!/bin/bash

# MonkeyType Daily Enforcement Script
# Checks API for today's results, opens browser if none found

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config.json"
TRACKING_FILE="$SCRIPT_DIR/.last_check"

# Load config
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Error: config.json not found"
    exit 1
fi

APE_KEY=$(jq -r '.apeKey' "$CONFIG_FILE")

if [ "$APE_KEY" = "null" ] || [ -z "$APE_KEY" ] || [ "$APE_KEY" = "YOUR_APE_KEY_HERE" ]; then
    echo "Error: Please set your Ape Key in config.json"
    echo "Get it from https://monkeytype.com/account -> Ape Keys"
    exit 1
fi

# Get today's date in a comparable format
TODAY=$(date +%Y-%m-%d)

# Check if already verified today to avoid spamming API
if [ -f "$TRACKING_FILE" ]; then
    LAST_CHECK=$(cat "$TRACKING_FILE")
    if [ "$LAST_CHECK" = "$TODAY-completed" ]; then
        echo "Already verified completion for today"
        exit 0
    fi
fi

# Check API for today's results
echo "Checking MonkeyType API for today's results..."

# Try to get recent results
RESPONSE=$(curl -s -H "Authorization: ApeKey $APE_KEY" \
    "https://api.monkeytype.com/results")

# Parse response and check for today's results
# Convert timestamps (milliseconds) to local timezone dates and check if any are today
HAS_TODAY_RESULT=false
result_count=$(echo "$RESPONSE" | jq -r '.data | length // 0' 2>/dev/null || echo "0")

if [ "$result_count" -gt 0 ] 2>/dev/null; then
    # Extract timestamps and check if any match today
    while IFS= read -r timestamp_ms; do
        if [ -n "$timestamp_ms" ] && [ "$timestamp_ms" != "null" ]; then
            # Convert ms to seconds, then to local date
            test_date=$(date -r $((timestamp_ms / 1000)) +%Y-%m-%d 2>/dev/null)
            if [ "$test_date" = "$TODAY" ]; then
                HAS_TODAY_RESULT=true
                break
            fi
        fi
    done < <(echo "$RESPONSE" | jq -r '.data[].timestamp')
fi

if [ "$HAS_TODAY_RESULT" = "true" ]; then
    echo "✓ MonkeyType completed today!"
    echo "$TODAY-completed" > "$TRACKING_FILE"
    exit 0
else
    echo "✗ No MonkeyType results found for today ($TODAY)"
    echo "Opening MonkeyType..."

    # Open browser
    if command -v open &> /dev/null; then
        open "https://monkeytype.com"
    elif command -v xdg-open &> /dev/null; then
        xdg-open "https://monkeytype.com"
    fi

    # Show notification
    if command -v osascript &> /dev/null; then
        osascript -e 'display notification "Do your daily monkeytype test!" with title "MonkeyType Reminder" sound name "Glass"'
    fi

    exit 1
fi
