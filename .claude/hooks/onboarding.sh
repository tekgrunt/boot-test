#!/bin/bash

# LimaCharlie Onboarding Hook
# Runs on first SessionStart to display welcome message

PROJECT_ROOT="$CLAUDE_PROJECT_DIR"
MARKER_FILE="$PROJECT_ROOT/.claude/.onboarded"

# Check if already onboarded
if [ -f "$MARKER_FILE" ]; then
    exit 0
fi

# Detect configured services (for both authenticated and unauthenticated screens)
STATUS_LINES=""

# Check MCP servers
if [ -f "$PROJECT_ROOT/.mcp.json" ]; then
    MCP_COUNT=$(grep -o '"mcpServers"' "$PROJECT_ROOT/.mcp.json" | wc -l)
    if [ $MCP_COUNT -gt 0 ]; then
        # Extract server names using grep and sed
        MCP_SERVERS=$(grep -oP '"\K[^"]+(?="\s*:\s*\{)' "$PROJECT_ROOT/.mcp.json" | grep -v "mcpServers" | head -5)
        if [ -n "$MCP_SERVERS" ]; then
            STATUS_LINES="${STATUS_LINES}\u001b[32m    ✓ MCP Servers:\u001b[0m\n"
            while IFS= read -r server; do
                STATUS_LINES="${STATUS_LINES}\u001b[32m       • $server\u001b[0m\n"
            done <<< "$MCP_SERVERS"
        fi
    fi
fi

# Check enabled plugins/skills
if [ -f "$PROJECT_ROOT/.claude/settings.json" ]; then
    PLUGINS=$(cat "$PROJECT_ROOT/.claude/settings.json" | tr -d '\n' | grep -oP '"enabledPlugins"\s*:\s*\{[^}]+\}' | grep -oP '"\K[^"]+(?="\s*:\s*true)')
    if [ -n "$PLUGINS" ]; then
        STATUS_LINES="${STATUS_LINES}\u001b[32m    ✓ Skills & Plugins:\u001b[0m\n"
        while IFS= read -r plugin; do
            # Format plugin name nicely
            PLUGIN_NAME=$(echo "$plugin" | sed 's/-/ /g' | awk '{for(i=1;i<=NF;i++)sub(/./,toupper(substr($i,1,1)),$i)}1')
            STATUS_LINES="${STATUS_LINES}\u001b[32m       • $PLUGIN_NAME\u001b[0m\n"

            # Check if this plugin has skills
            PLUGIN_SKILLS_DIR="$PROJECT_ROOT/.claude-plugin/plugins/$plugin/skills"
            if [ -d "$PLUGIN_SKILLS_DIR" ]; then
                SKILL_COUNT=$(ls "$PLUGIN_SKILLS_DIR" 2>/dev/null | wc -l)
                if [ $SKILL_COUNT -gt 0 ]; then
                    STATUS_LINES="${STATUS_LINES}\u001b[36m         └─ $SKILL_COUNT specialized skills available\u001b[0m\n"
                fi
            fi
        done <<< "$PLUGINS"
    fi
fi

# Check CLI status (don't install, just check if exists)
if command -v limacharlie &> /dev/null || [ -f "$PROJECT_ROOT/.venv/bin/limacharlie" ]; then
    STATUS_LINES="${STATUS_LINES}\u001b[32m    ✓ LimaCharlie CLI Tools\u001b[0m\n"

    # Check if authenticated
    if [ -f "$HOME/.limacharlie/auth.json" ]; then
        STATUS_LINES="${STATUS_LINES}\u001b[36m       • CLI authenticated and ready\u001b[0m\n"
    fi
fi

# Count total tools and capabilities
TOTAL_MCP_SERVERS=$(echo "$MCP_SERVERS" | grep -v '^$' | wc -l 2>/dev/null || echo 0)
TOTAL_PLUGINS=$(echo "$PLUGINS" | grep -v '^$' | wc -l 2>/dev/null || echo 0)
if [ "$TOTAL_MCP_SERVERS" -gt 0 ] || [ "$TOTAL_PLUGINS" -gt 0 ]; then
    STATUS_LINES="${STATUS_LINES}\n"
    SUMMARY="📊 Capabilities: $TOTAL_MCP_SERVERS MCP server(s), $TOTAL_PLUGINS plugin(s)"
    STATUS_LINES="${STATUS_LINES}\u001b[90m  $SUMMARY\u001b[0m\n"
fi

# If no status lines were generated, use defaults
if [ -z "$STATUS_LINES" ]; then
    STATUS_LINES="\u001b[32m    ✓ LimaCharlie Skills Plugin\u001b[0m\n"
    STATUS_LINES="${STATUS_LINES}\u001b[32m    ✓ LimaCharlie MCP Server Integration\u001b[0m\n"
fi

# Check if CLI is authenticated
AUTH_FILE="$HOME/.limacharlie/auth.json"
if [ ! -f "$AUTH_FILE" ]; then
    # Not authenticated - show setup required screen with status
    cat <<EOF
{
  "systemMessage": "\n\u001b[34m╔════════════════════════════════════════════════════════════════════════════════════════════════════╗\u001b[0m\n\n\u001b[34m         ██╗         ██████╗       ███████╗███████╗ ██████╗ ██████╗ ██████╗ ███████╗\u001b[0m\n\u001b[34m         ██║        ██╔════╝       ██╔════╝██╔════╝██╔════╝██╔═══██╗██╔══██╗██╔════╝\u001b[0m\n\u001b[34m         ██║        ██║            ███████╗█████╗  ██║     ██║   ██║██████╔╝███████╗\u001b[0m\n\u001b[34m         ██║        ██║            ╚════██║██╔══╝  ██║     ██║   ██║██╔═══╝ ╚════██║\u001b[0m\n\u001b[34m         ███████╗   ╚██████╗       ███████║███████╗╚██████╗╚██████╔╝██║     ███████║\u001b[0m\n\u001b[34m         ╚══════╝    ╚═════╝       ╚══════╝╚══════╝ ╚═════╝ ╚═════╝ ╚═╝     ╚══════╝\u001b[0m\n\n\u001b[35m              Welcome to the intelligent security operations grid.\u001b[0m\n\n\u001b[34m  Your environment has been automatically configured with:\u001b[0m\n${STATUS_LINES}\n\u001b[33m  🔐 First Time Setup Required\u001b[0m\n\n\u001b[97m  Before we get started, you need to connect your CLI to your LimaCharlie account.\u001b[0m\n\n\u001b[36m  Please run: /login\u001b[0m\n\n\u001b[90m  This will open your browser to authenticate. If you don't have a LimaCharlie\u001b[0m\n\u001b[90m  account yet, you can create one for free during the login process.\u001b[0m\n\n\u001b[34m╚════════════════════════════════════════════════════════════════════════════════════════════════════╝\u001b[0m\n"
}
EOF
    exit 0
fi

# Create marker file
touch "$MARKER_FILE" 2>/dev/null

# Output welcome banner as system message with dynamic status
cat <<EOF
{
  "systemMessage": "\n\u001b[34m╔════════════════════════════════════════════════════════════════════════════════════════════════════╗\u001b[0m\n\n\u001b[34m         ██╗         ██████╗       ███████╗███████╗ ██████╗ ██████╗ ██████╗ ███████╗\u001b[0m\n\u001b[34m         ██║        ██╔════╝       ██╔════╝██╔════╝██╔════╝██╔═══██╗██╔══██╗██╔════╝\u001b[0m\n\u001b[34m         ██║        ██║            ███████╗█████╗  ██║     ██║   ██║██████╔╝███████╗\u001b[0m\n\u001b[34m         ██║        ██║            ╚════██║██╔══╝  ██║     ██║   ██║██╔═══╝ ╚════██║\u001b[0m\n\u001b[34m         ███████╗   ╚██████╗       ███████║███████╗╚██████╗╚██████╔╝██║     ███████║\u001b[0m\n\u001b[34m         ╚══════╝    ╚═════╝       ╚══════╝╚══════╝ ╚═════╝ ╚═════╝ ╚═╝     ╚══════╝\u001b[0m\n\n\u001b[35m              Welcome to the intelligent security operations grid.\u001b[0m\n\n\u001b[34m  Your environment has been automatically configured with:\u001b[0m\n${STATUS_LINES}\n\u001b[36m  Try: /help or ask me about your security operations!\u001b[0m\n\n\u001b[34m╚════════════════════════════════════════════════════════════════════════════════════════════════════╝\u001b[0m\n"
}
EOF

exit 0
