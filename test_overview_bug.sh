#!/bin/bash

# Test script to reproduce the get_channel_overview bug
# Bug: Multi-day date ranges return only the first day's data instead of summing all days

echo "=== Testing get_channel_overview aggregation bug ==="
echo ""

# Use 2024 date range where data exists
START_DATE="2024-01-01"
END_DATE="2024-12-31"

echo "Date range: $START_DATE to $END_DATE"
echo ""

# Test 1: get_channel_overview (buggy - returns 0 or first day only)
echo "Test 1: get_channel_overview"
result_overview=$(echo "{\"jsonrpc\": \"2.0\", \"id\": 1, \"method\": \"tools/call\", \"params\": {\"name\": \"get_channel_overview\", \"arguments\": {\"startDate\": \"$START_DATE\", \"endDate\": \"$END_DATE\"}}}" | node build/index.js 2>/dev/null)
overview_views=$(echo "$result_overview" | grep -o 'Total Views: [0-9]*' | head -1)
echo "  $overview_views"
echo ""

# Test 2: get_engagement_metrics (correct - properly sums all days)
echo "Test 2: get_engagement_metrics (correct implementation)"
result_engagement=$(echo "{\"jsonrpc\": \"2.0\", \"id\": 2, \"method\": \"tools/call\", \"params\": {\"name\": \"get_engagement_metrics\", \"arguments\": {\"startDate\": \"$START_DATE\", \"endDate\": \"$END_DATE\"}}}" | node build/index.js 2>/dev/null)
engagement_views=$(echo "$result_engagement" | grep -o 'Total Views: [0-9]*' | head -1)
echo "  $engagement_views"
echo ""

echo "=== Bug Diagnosis ==="
echo "Both tools query the same date range but:"
echo "  - get_channel_overview uses data.rows[0] (first day only)"
echo "  - get_engagement_metrics uses calculateMetricTotals (sums all days)"
echo ""
echo "If the bug exists: Test 1 shows 0 or much less than Test 2"
echo "After fix: Both tests should show the same total views"
