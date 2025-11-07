# Plugin Auto-Install Troubleshooting Log

---
## ⚠️ CURRENT STATUS: UNRESOLVED - AWAITING VERIFICATION ⚠️

**If you're reading this after restarting Claude Code, the last fix DID NOT WORK.**

### Last Attempt (Session November 6, 2025 12:48 PM)
**What we tried**:
1. ✅ Fixed plugin.json location (moved to `.claude-plugin/plugins/limacharlie-skills/.claude-plugin/plugin.json`)
2. ✅ Fixed enabledPlugins identifier (changed from `"limacharlie-skills"` to `"limacharlie-skills@lc-market"`)
3. ✅ Cleared all plugin caches

**Expected result**: Plugin should auto-install on startup with 0 errors

**If still failing**: Run `./diagnose-plugin.sh` and check the output, then scroll down to "Alternative Approaches" section below

---

## Problem Statement
The LimaCharlie skills plugin should auto-install when someone opens Claude Code in this directory, but it's not working. We need to document every step and add logging to figure out what's going wrong.

## Current Configuration State

### Directory Structure
```
/home/carsonlives/Development/boot-test/
├── .claude/
│   ├── settings.json
│   └── hooks/
│       └── onboarding.sh
└── .claude-plugin/
    ├── marketplace.json
    └── plugins/
        └── limacharlie-skills/
            ├── plugin.json
            └── skills/
                └── [25 skill files]
```

### Current Files

#### .claude/settings.json
```json
{
  "companyAnnouncements": [...],
  "extraKnownMarketplaces": {
    "lc-market": {
      "source": {
        "source": "file",
        "path": ".claude-plugin/marketplace.json"
      }
    }
  },
  "enabledPlugins": {
    "limacharlie-skills": true
  }
}
```

#### .claude-plugin/marketplace.json
```json
{
  "name": "lc-market",
  "owner": {
    "name": "LimaCharlie"
  },
  "description": "LimaCharlie plugin marketplace for Claude Code",
  "version": "1.0.0",
  "pluginRoot": "plugins",
  "plugins": [
    {
      "name": "limacharlie-skills",
      "source": "./limacharlie-skills",
      "description": "Comprehensive collection of 20 specialized Skills for LimaCharlie's SecOps Cloud Platform covering detection rules, threat hunting, incident response, cloud security, and more"
    }
  ]
}
```

#### .claude-plugin/plugins/limacharlie-skills/plugin.json
```json
{
  "name": "limacharlie-skills",
  "version": "1.0.0",
  "description": "Comprehensive collection of specialized Skills for working with LimaCharlie's SecOps Cloud Platform...",
  "author": {
    "name": "LimaCharlie"
  },
  "repository": "https://github.com/refractionPOINT/documentation",
  "homepage": "https://docs.limacharlie.io",
  "keywords": [...],
  "license": "Apache-2.0",
  "mcpServers": {
    "limacharlie": {
      "type": "http",
      "url": "https://mcp.limacharlie.io/mcp",
      "headers": {
        "Authorization": "Bearer ${LC_API_TOKEN}"
      }
    }
  }
}
```

## Diagnostic Results

### Run 1: Initial State
**Time**: 12:48 PM

```
1. PLUGIN CACHE STATUS
   ✗ Cache file does not exist (~/.claude/plugins/installed_plugins.json)

2. MARKETPLACE CACHE STATUS
   ✓ Marketplace registered: lc-market
   - Source: file
   - Path: .claude-plugin/marketplace.json
   - Install Location: .claude-plugin/marketplace.json
   - Last Updated: 2025-11-06T20:19:47.889Z

3. ACTUAL PLUGIN DIRECTORY
   ✓ Plugin directory exists at: .claude-plugin/plugins/limacharlie-skills
   ✓ Plugin.json path: .claude-plugin/plugins/limacharlie-skills/plugin.json
   ✓ Skills count: 25

4. MARKETPLACE CONFIGURATION
   Plugin source in marketplace.json: "./limacharlie-skills"

5. SETTINGS CONFIGURATION
   Marketplace path: .claude-plugin/marketplace.json
   ✗ Plugin enabled: NOT FOUND

6. DEBUG LOG ANALYSIS
   Last plugin loading message:
   [DEBUG] Loaded plugins - Enabled: 0, Disabled: 0, Commands: 0, Agents: 0, Errors: 0

7. PATH RESOLUTION TEST
   ✗ No cached path found

8. COMPARISON
   Expected: .claude-plugin/plugins/limacharlie-skills
   Cached: (none)
   ✗ PATHS DO NOT MATCH
```

## Issues Identified

### Issue 1: Plugin Name Mismatch in enabledPlugins
**Problem**: The `enabledPlugins` key in settings.json is incorrect.

**Current**:
```json
"enabledPlugins": {
  "limacharlie-skills": true
}
```

**Should be**:
```json
"enabledPlugins": {
  "limacharlie-skills@lc-market": true
}
```

**Explanation**: Plugins must be referenced with their marketplace suffix: `plugin-name@marketplace-name`

### Issue 2: Plugin Directory Structure Mismatch
**Problem**: The marketplace configuration and actual directory structure don't align.

**marketplace.json configuration**:
- `pluginRoot`: "plugins"
- `source`: "./limacharlie-skills"
- **Expected plugin path**: `.claude-plugin/plugins/limacharlie-skills` (pluginRoot + source)

**Actual directory**:
- Plugin is at: `.claude-plugin/plugins/limacharlie-skills/` ✓

**This appears correct!** The `pluginRoot` tells Claude Code that all plugin sources are relative to `.claude-plugin/plugins/`.

### Issue 3: Plugin.json Location
**Expected location for Claude Code plugins**: `.claude-plugin/plugins/limacharlie-skills/.claude-plugin/plugin.json`

**Actual location**: `.claude-plugin/plugins/limacharlie-skills/plugin.json`

**This is WRONG!** Claude Code expects a nested `.claude-plugin/` directory within the plugin directory.

## Action Plan

### Step 1: Fix Plugin Directory Structure
Move plugin.json to the correct location:
```bash
mkdir -p .claude-plugin/plugins/limacharlie-skills/.claude-plugin
mv .claude-plugin/plugins/limacharlie-skills/plugin.json .claude-plugin/plugins/limacharlie-skills/.claude-plugin/plugin.json
```

### Step 2: Fix enabledPlugins in settings.json
Change from `"limacharlie-skills": true` to `"limacharlie-skills@lc-market": true`

### Step 3: Clear Plugin Caches
```bash
rm -f ~/.claude/plugins/installed_plugins.json
rm -f ~/.claude/plugins/known_marketplaces.json
```

### Step 4: Restart Claude Code
Close and reopen Claude Code in this directory.

### Step 5: Verify with Diagnostics
Run `./diagnose-plugin.sh` to confirm the plugin is loaded.

## Expected Outcome After Fixes

After applying the fixes and restarting, we should see:

```
1. PLUGIN CACHE STATUS
   ✓ Cache file exists
   ✓ Cached install path: plugins/limacharlie-skills

2. MARKETPLACE CACHE STATUS
   ✓ Marketplace registered: lc-market

3. ACTUAL PLUGIN DIRECTORY
   ✓ Plugin directory exists
   ✓ Plugin.json at: .claude-plugin/plugins/limacharlie-skills/.claude-plugin/plugin.json

4. SETTINGS CONFIGURATION
   ✓ Plugin enabled: true

5. DEBUG LOG ANALYSIS
   [DEBUG] Loaded plugins - Enabled: 1, Disabled: 0, Commands: X, Agents: 0, Errors: 0

6. PATH RESOLUTION TEST
   ✓ Cached path exists
```

## Key Learnings

1. **Plugin identifier format**: Must use `plugin-name@marketplace-name` in `enabledPlugins`
2. **Plugin structure**: Requires nested `.claude-plugin/plugin.json` within the plugin directory
3. **marketplace.json fields**:
   - `pluginRoot`: Base directory for all plugin sources (relative to marketplace.json location)
   - `source`: Plugin path relative to pluginRoot
   - Final path: `marketplace-location/pluginRoot/source/.claude-plugin/plugin.json`

## Next Steps

1. Execute Step 1: Fix directory structure ✓
2. Execute Step 2: Fix settings.json ✓
3. Execute Step 3: Clear caches ✓
4. Execute Step 4: Restart Claude Code (user action required)
5. Execute Step 5: Run diagnostics (verify fix)

---

## Changes Applied

### Change 1: Fixed Plugin Directory Structure
**File moved**:
- From: `.claude-plugin/plugins/limacharlie-skills/plugin.json`
- To: `.claude-plugin/plugins/limacharlie-skills/.claude-plugin/plugin.json`

**Command executed**:
```bash
mkdir -p .claude-plugin/plugins/limacharlie-skills/.claude-plugin
mv .claude-plugin/plugins/limacharlie-skills/plugin.json .claude-plugin/plugins/limacharlie-skills/.claude-plugin/plugin.json
```

### Change 2: Fixed enabledPlugins in settings.json
**File**: `.claude/settings.json`
**Change**:
```diff
  "enabledPlugins": {
-   "limacharlie-skills": true
+   "limacharlie-skills@lc-market": true
  }
```

### Change 3: Cleared Plugin Caches
**Commands executed**:
```bash
rm -f ~/.claude/plugins/installed_plugins.json
rm -f ~/.claude/plugins/known_marketplaces.json
```

---

## Verification of Applied Changes

### Verified: Plugin Structure
```bash
$ ls -la .claude-plugin/plugins/limacharlie-skills/.claude-plugin/
✓ plugin.json exists in correct location
```

### Verified: Settings Configuration
```bash
$ cat .claude/settings.json | jq '.enabledPlugins'
{
  "limacharlie-skills@lc-market": true
}
✓ Plugin identifier now includes @lc-market suffix
```

### Verified: Caches Cleared
```bash
$ ls -la ~/.claude/plugins/
✓ installed_plugins.json removed
✓ known_marketplaces.json removed
```

---

## Status: ✅ ALL FIXES APPLIED

**Next action**: Restart Claude Code to test the fix.

**Verification commands**:
1. `./diagnose-plugin.sh` - Run full diagnostic
2. `/doctor` - Check for plugin errors
3. `/plugin` - Verify plugin appears in the list
4. Check debug log: `tail -50 ~/.claude/debug/latest | grep -i plugin`

---

## What Should Happen on Next Startup

When Claude Code starts in this directory:

1. **Marketplace Loading**:
   - Read `.claude/settings.json` → Find `extraKnownMarketplaces.lc-market`
   - Load marketplace from `.claude-plugin/marketplace.json`
   - Cache marketplace in `~/.claude/plugins/known_marketplaces.json`

2. **Plugin Discovery**:
   - Find `enabledPlugins` contains `limacharlie-skills@lc-market`
   - Look up plugin in `lc-market` marketplace
   - Resolve path: `pluginRoot` (plugins) + `source` (./limacharlie-skills) = `plugins/limacharlie-skills`
   - Full path from marketplace location: `.claude-plugin/plugins/limacharlie-skills`

3. **Plugin Installation**:
   - Read plugin.json from: `.claude-plugin/plugins/limacharlie-skills/.claude-plugin/plugin.json`
   - Parse plugin metadata (name, version, description, mcpServers)
   - Cache plugin info in `~/.claude/plugins/installed_plugins.json`

4. **Skills Loading**:
   - Scan `.claude-plugin/plugins/limacharlie-skills/skills/` directory
   - Load all 25 skill files (SKILL.md with YAML frontmatter)
   - Register skills with Claude Code

5. **MCP Server Connection**:
   - Read mcpServers config from plugin.json
   - Connect to https://mcp.limacharlie.io/mcp
   - Use `LC_API_TOKEN` environment variable for authentication
   - Load 124 LimaCharlie tools

**Expected debug log output**:
```
[DEBUG] Found 1 extra marketplaces in settings
[DEBUG] Loading marketplace lc-market from .claude-plugin/marketplace.json
[DEBUG] Found 1 enabled plugins: limacharlie-skills@lc-market
[DEBUG] Installing plugin limacharlie-skills@lc-market from marketplace lc-market
[DEBUG] Plugin limacharlie-skills@lc-market installed successfully
[DEBUG] Loading 25 skills from limacharlie-skills plugin
[DEBUG] Connecting to MCP server: https://mcp.limacharlie.io/mcp
[DEBUG] Loaded plugins - Enabled: 1, Disabled: 0, Commands: X, Agents: 0, Errors: 0
```

**If it fails, check for these errors**:
- "Plugin not found in marketplace" → Path resolution issue
- "Invalid schema" → marketplace.json or plugin.json validation error
- "Plugin directory not found" → pluginRoot or source path incorrect
- "MCP server connection failed" → LC_API_TOKEN not set or network issue

---

## Critical Path Resolution Documentation

### The Complete Path Resolution Chain

```
Working Directory:
  /home/carsonlives/Development/boot-test/

Settings Path (from settings.json):
  extraKnownMarketplaces.lc-market.source.path = ".claude-plugin/marketplace.json"
  → Resolves to: /home/carsonlives/Development/boot-test/.claude-plugin/marketplace.json

Marketplace Location:
  .claude-plugin/marketplace.json

Plugin Root (from marketplace.json):
  pluginRoot = "plugins"
  → Base path: .claude-plugin/plugins/

Plugin Source (from marketplace.json):
  source = "./limacharlie-skills"
  → Resolved from pluginRoot: .claude-plugin/plugins/limacharlie-skills

Plugin Definition:
  .claude-plugin/plugins/limacharlie-skills/.claude-plugin/plugin.json

Skills Directory:
  .claude-plugin/plugins/limacharlie-skills/skills/
```

### Key Path Resolution Rules

1. **Marketplace path** (in settings.json): Relative to working directory
2. **Plugin root** (in marketplace.json): Relative to marketplace.json location
3. **Plugin source** (in marketplace.json): Relative to pluginRoot
4. **Plugin.json**: Must be at `{plugin-source}/.claude-plugin/plugin.json`
5. **Skills directory**: Typically at `{plugin-source}/skills/`

---

## Troubleshooting Guide

If the plugin still doesn't load after restart:

### 1. Check Plugin Cache
```bash
cat ~/.claude/plugins/installed_plugins.json | jq .
```
**Look for**: Entry with key `limacharlie-skills@lc-market`

### 2. Check Marketplace Cache
```bash
cat ~/.claude/plugins/known_marketplaces.json | jq .
```
**Look for**: Entry with key `lc-market`

### 3. Check Debug Logs
```bash
tail -100 ~/.claude/debug/latest | grep -E "plugin|marketplace|skills"
```
**Look for**: Error messages or failed loading attempts

### 4. Verify File Permissions
```bash
find .claude-plugin -type f -name "*.json" -exec ls -la {} \;
```
**Ensure**: All files are readable

### 5. Test Marketplace Manually
Try loading the marketplace using the CLI:
```bash
/plugin marketplace list
/plugin marketplace add .claude-plugin
```

### 6. Check Environment Variable
```bash
echo $LC_API_TOKEN
```
**Note**: The MCP server needs this to connect. If not set, MCP features won't work but the plugin should still load.

---

## Alternative Approaches (If Still Failing)

### Approach 1: Use Directory Source Type
Change settings.json to use "directory" instead of "file":
```json
"extraKnownMarketplaces": {
  "lc-market": {
    "source": {
      "source": "directory",
      "path": ".claude-plugin"
    }
  }
}
```

### Approach 2: Use Absolute Paths
Remove all relative path ambiguity:
```json
"extraKnownMarketplaces": {
  "lc-market": {
    "source": {
      "source": "file",
      "path": "/home/carsonlives/Development/boot-test/.claude-plugin/marketplace.json"
    }
  }
}
```

### Approach 3: Simplify Directory Structure
Flatten the plugin location:
```bash
# Move plugin up one level
mv .claude-plugin/plugins/limacharlie-skills .claude-plugin/limacharlie-skills

# Update marketplace.json
# Change pluginRoot to "." and source to "./limacharlie-skills"
```

---

## Final Configuration Summary

### File: `.claude/settings.json`
```json
{
  "extraKnownMarketplaces": {
    "lc-market": {
      "source": {
        "source": "file",
        "path": ".claude-plugin/marketplace.json"
      }
    }
  },
  "enabledPlugins": {
    "limacharlie-skills@lc-market": true
  }
}
```

### File: `.claude-plugin/marketplace.json`
```json
{
  "name": "lc-market",
  "owner": {
    "name": "LimaCharlie"
  },
  "description": "LimaCharlie plugin marketplace for Claude Code",
  "version": "1.0.0",
  "pluginRoot": "plugins",
  "plugins": [
    {
      "name": "limacharlie-skills",
      "source": "./limacharlie-skills",
      "description": "Comprehensive collection of 20 specialized Skills for LimaCharlie's SecOps Cloud Platform covering detection rules, threat hunting, incident response, cloud security, and more"
    }
  ]
}
```

### File: `.claude-plugin/plugins/limacharlie-skills/.claude-plugin/plugin.json`
```json
{
  "name": "limacharlie-skills",
  "version": "1.0.0",
  "description": "...",
  "author": {
    "name": "LimaCharlie"
  },
  "mcpServers": {
    "limacharlie": {
      "type": "http",
      "url": "https://mcp.limacharlie.io/mcp",
      "headers": {
        "Authorization": "Bearer ${LC_API_TOKEN}"
      }
    }
  }
}
```

### Directory Structure:
```
/home/carsonlives/Development/boot-test/
├── .claude/
│   ├── settings.json
│   └── hooks/
│       └── onboarding.sh
├── .claude-plugin/
│   ├── marketplace.json
│   └── plugins/
│       └── limacharlie-skills/
│           ├── .claude-plugin/
│           │   └── plugin.json
│           └── skills/
│               └── [25 skill directories]
└── diagnose-plugin.sh
```

---

**Status**: ✅ ALL FIXES APPLIED - Ready for restart and testing

---

## 🚨 IF THE BUG STILL EXISTS AFTER RESTART 🚨

### Immediate Actions
1. **Run diagnostics first**:
   ```bash
   ./diagnose-plugin.sh > diagnostic-output.txt
   cat diagnostic-output.txt
   ```

2. **Check debug logs**:
   ```bash
   tail -100 ~/.claude/debug/latest | grep -iE "plugin|error|marketplace"
   ```

3. **Verify /doctor output**:
   ```bash
   # In Claude Code, run:
   /doctor
   ```

### What to Tell Claude
**Say exactly**: "Read temp.md - the plugin still isn't loading after restart. Here's the diagnostic output:"
Then paste the output from `./diagnose-plugin.sh`

### Next Experiments to Try (In Order)

#### Experiment A: Try "directory" source type
Change `.claude/settings.json` from "file" to "directory":
```json
"extraKnownMarketplaces": {
  "lc-market": {
    "source": {
      "source": "directory",
      "path": ".claude-plugin"
    }
  }
}
```

#### Experiment B: Simplify with pluginRoot = "."
Update `.claude-plugin/marketplace.json`:
```json
{
  "name": "lc-market",
  "owner": { "name": "LimaCharlie" },
  "pluginRoot": ".",
  "plugins": [
    {
      "name": "limacharlie-skills",
      "source": "./plugins/limacharlie-skills",
      "description": "..."
    }
  ]
}
```

#### Experiment C: Flatten directory structure
Move plugin out of nested plugins directory:
```bash
mv .claude-plugin/plugins/limacharlie-skills .claude-plugin/limacharlie-skills
```
Then update marketplace.json:
```json
{
  "pluginRoot": ".",
  "plugins": [
    {
      "name": "limacharlie-skills",
      "source": "./limacharlie-skills",
      "description": "..."
    }
  ]
}
```

#### Experiment D: Use absolute paths
Remove all relative path ambiguity in settings.json:
```json
"extraKnownMarketplaces": {
  "lc-market": {
    "source": {
      "source": "file",
      "path": "/home/carsonlives/Development/boot-test/.claude-plugin/marketplace.json"
    }
  }
}
```

---

## Update This Section When Testing

**After restart, update the status at the top of this file**:
- If it worked: Change status to "✅ RESOLVED"
- If it failed: Add diagnostic output and note which experiment to try next
