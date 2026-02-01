#!/bin/bash

# Test script to verify formatChannelOverview output
# Shows full formatted output to verify formatting hasn't changed

echo "=== Verifying formatChannelOverview output ==="
echo ""

# Test with a single day (simulates the "working" case with one row)
echo "Test 1: Single day (2024-06-15) - single row scenario"
echo "----------------------------------------"
result_single=$(echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "get_channel_overview", "arguments": {"startDate": "2024-06-15", "endDate": "2024-06-15"}}}' | node build/index.js 2>/dev/null)
echo "$result_single" | sed 's/.*"text":"//' | sed 's/"}]}.*//' | sed 's/\\n/\n/g'
echo ""

# Test with multi-day range (the case that was broken)
echo "Test 2: Multi-day range (2024-01-01 to 2024-12-31)"
echo "----------------------------------------"
result_multi=$(echo '{"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "get_channel_overview", "arguments": {"startDate": "2024-01-01", "endDate": "2024-12-31"}}}' | node build/index.js 2>/dev/null)
echo "$result_multi" | sed 's/.*"text":"//' | sed 's/"}]}.*//' | sed 's/\\n/\n/g'
echo ""

echo "=== Expected format ==="
echo "Both outputs should have the same structure:"
echo "  - Channel Health Overview header"
echo "  - Key Metrics section with Total Views, Watch Time, Subscribers, Duration"
echo "  - Note about the time period"
