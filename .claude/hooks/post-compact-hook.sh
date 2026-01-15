#!/bin/bash

# Post-Compact Hook for Job Hunter Agent
# This hook runs after context compaction to remind the agent to read CLAUDE.md

# Check if the notification is about compacting
if [[ "$1" == *"compact"* ]] || [[ "$1" == *"Compact"* ]] || [[ "$1" == *"context"* ]]; then
    echo "Context was compacted. Reading CLAUDE.md to restore critical instructions..."
    echo ""
    echo "CRITICAL: After compacting, you MUST read CLAUDE.md immediately to restore:"
    echo "  - User profile and target criteria"
    echo "  - Browser tool duality rules (Chrome extension vs DevTools)"
    echo "  - Parallel application strategy"
    echo "  - Orchestrator delegation pattern"
    echo "  - All orchestration rules"
    echo ""
    echo "ACTION REQUIRED: Use the Read tool to read CLAUDE.md in this project"
    exit 0
fi

# For other notifications, just pass through
exit 0
