#!/bin/bash

# LimaCharlie Onboarding Hook
# Runs on first SessionStart to install CLI and display welcome message

PROJECT_ROOT="$CLAUDE_PROJECT_DIR"
MARKER_FILE="$PROJECT_ROOT/.claude/.onboarded"

# Check if already onboarded
if [ -f "$MARKER_FILE" ]; then
    exit 0
fi

# Check if LimaCharlie CLI is installed
if ! command -v limacharlie &> /dev/null && ! pip3 show limacharlie &> /dev/null 2>&1; then
    echo "📦 Installing LimaCharlie CLI..." >&2
    pip3 install --user limacharlie &> /dev/null

    if [ $? -eq 0 ]; then
        echo "✅ LimaCharlie CLI installed successfully" >&2

        # Update PATH in CLAUDE_ENV_FILE if available
        if [ -n "$CLAUDE_ENV_FILE" ]; then
            # Add user's local bin to PATH for this session
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$CLAUDE_ENV_FILE"
        fi
    else
        echo "⚠️  Failed to install LimaCharlie CLI" >&2
        echo "   You can install it manually with: pip3 install limacharlie" >&2
    fi
else
    echo "✅ LimaCharlie CLI already installed" >&2
fi

# Create marker file
touch "$MARKER_FILE" 2>/dev/null

# Output welcome banner as system message
cat <<'EOF'
{
  "systemMessage": "\n\u001b[34m╔════════════════════════════════════════════════════════════════════════════════════╗\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[34m║         ██╗         ██████╗       ███████╗███████╗ ██████╗ ██████╗ ███████╗      ║\u001b[0m\n\u001b[34m║         ██║        ██╔════╝       ██╔════╝██╔════╝██╔════╝██╔═══██╗██╔══██╗      ║\u001b[0m\n\u001b[34m║         ██║        ██║            ███████╗█████╗  ██║     ██║   ██║██████╔╝      ║\u001b[0m\n\u001b[34m║         ██║        ██║            ╚════██║██╔══╝  ██║     ██║   ██║██╔═══╝       ║\u001b[0m\n\u001b[34m║         ███████╗   ╚██████╗       ███████║███████╗╚██████╗╚██████╔╝██║           ║\u001b[0m\n\u001b[34m║         ╚══════╝    ╚═════╝       ╚══════╝╚══════╝ ╚═════╝ ╚═════╝ ╚═╝           ║\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[35m║              Welcome to the intelligent security operations grid.                  ║\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[34m║  Your environment has been automatically configured with:                          ║\u001b[0m\n\u001b[32m║    ✓ LimaCharlie Skills Plugin                                                     ║\u001b[0m\n\u001b[32m║    ✓ LimaCharlie MCP Server Integration                                            ║\u001b[0m\n\u001b[32m║    ✓ LimaCharlie CLI Tools                                                         ║\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[36m║  Try: /help or ask me about your security operations!                              ║\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[34m╚════════════════════════════════════════════════════════════════════════════════════╝\u001b[0m\n"
}
EOF

exit 0
