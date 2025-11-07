#!/bin/bash
# Plugin Diagnostic Script for limacharlie-skills@lc-market
# Run this after restarting Claude Code to gather diagnostic info

echo "==================================="
echo "Plugin Diagnostic Report"
echo "Timestamp: $(date)"
echo "==================================="
echo

echo "1. PLUGIN CACHE STATUS"
echo "-----------------------------------"
if [ -f ~/.claude/plugins/installed_plugins.json ]; then
    echo "✓ Cache file exists"
    echo "Content:"
    cat ~/.claude/plugins/installed_plugins.json | jq '.'
    echo
    echo "Cached install path:"
    jq -r '.plugins["limacharlie-skills@lc-market"].installPath // "NOT FOUND"' ~/.claude/plugins/installed_plugins.json
else
    echo "✗ Cache file does not exist"
fi
echo

echo "2. MARKETPLACE CACHE STATUS"
echo "-----------------------------------"
cat ~/.claude/plugins/known_marketplaces.json | jq '.'
echo

echo "3. ACTUAL PLUGIN DIRECTORY"
echo "-----------------------------------"
if [ -d ".claude-plugin/plugins/limacharlie-skills" ]; then
    echo "✓ Plugin directory exists at: .claude-plugin/plugins/limacharlie-skills"
    echo "Plugin.json path:"
    find .claude-plugin/plugins/limacharlie-skills -name "plugin.json" -type f
    echo "Skills count:"
    find .claude-plugin/plugins/limacharlie-skills/skills -name "SKILL.md" -type f | wc -l
else
    echo "✗ Plugin directory NOT FOUND"
fi
echo

echo "4. MARKETPLACE CONFIGURATION"
echo "-----------------------------------"
echo "From .claude-plugin/marketplace.json:"
cat .claude-plugin/marketplace.json | jq '.plugins[] | select(.name == "limacharlie-skills") | .source'
echo

echo "5. SETTINGS CONFIGURATION"
echo "-----------------------------------"
echo "Marketplace path:"
cat .claude/settings.json | jq -r '.extraKnownMarketplaces["lc-market"].source.path // "NOT FOUND"'
echo "Plugin enabled:"
cat .claude/settings.json | jq -r '.enabledPlugins["limacharlie-skills@lc-market"] // "NOT FOUND"'
echo

echo "6. DEBUG LOG ANALYSIS"
echo "-----------------------------------"
echo "Recent plugin-related errors:"
grep -i "plugin.*error\|plugin directory not found" ~/.claude/debug/latest | tail -5
echo

echo "7. PATH RESOLUTION TEST"
echo "-----------------------------------"
CACHED_PATH=$(jq -r '.plugins["limacharlie-skills@lc-market"].installPath // ""' ~/.claude/plugins/installed_plugins.json 2>/dev/null)
if [ -n "$CACHED_PATH" ]; then
    echo "Cached path: $CACHED_PATH"
    if [ -d "$CACHED_PATH" ]; then
        echo "✓ Cached path EXISTS"
    else
        echo "✗ Cached path DOES NOT EXIST"
        echo "Checking if correct path exists:"
        if [ -d ".claude-plugin/plugins/limacharlie-skills" ]; then
            echo "✓ Correct path exists: .claude-plugin/plugins/limacharlie-skills"
        fi
    fi
else
    echo "No cached path found"
fi
echo

echo "8. COMPARISON"
echo "-----------------------------------"
echo "Expected: .claude-plugin/plugins/limacharlie-skills"
echo "Cached:   $CACHED_PATH"
if [ "$CACHED_PATH" = ".claude-plugin/plugins/limacharlie-skills" ]; then
    echo "✓ PATHS MATCH!"
else
    echo "✗ PATHS DO NOT MATCH"
fi
echo

echo "==================================="
echo "End of diagnostic report"
echo "==================================="
