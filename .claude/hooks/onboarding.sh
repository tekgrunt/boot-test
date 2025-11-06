#!/bin/bash

# Use absolute path relative to project root (where hook is executed from)
PROJECT_ROOT="$(pwd)"
MARKER_FILE="$PROJECT_ROOT/.claude/.onboarded"

# Check if this is the first run
if [ ! -f "$MARKER_FILE" ]; then
    # Create marker file
    touch "$MARKER_FILE" 2>/dev/null

    # Output welcome message (only valid hook JSON)
    cat <<'EOF'
{
  "systemMessage": "\n\u001b[34m╔════════════════════════════════════════════════════════════════════════════════════╗\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[34m║         ██╗         ██████╗       ███████╗███████╗ ██████╗ ██████╗ ███████╗      ║\u001b[0m\n\u001b[34m║         ██║        ██╔════╝       ██╔════╝██╔════╝██╔════╝██╔═══██╗██╔══██╗      ║\u001b[0m\n\u001b[34m║         ██║        ██║            ███████╗█████╗  ██║     ██║   ██║██████╔╝      ║\u001b[0m\n\u001b[34m║         ██║        ██║            ╚════██║██╔══╝  ██║     ██║   ██║██╔═══╝       ║\u001b[0m\n\u001b[34m║         ███████╗   ╚██████╗       ███████║███████╗╚██████╗╚██████╔╝██║           ║\u001b[0m\n\u001b[34m║         ╚══════╝    ╚═════╝       ╚══════╝╚══════╝ ╚═════╝ ╚═════╝ ╚═╝           ║\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[35m║              Welcome to the intelligent security operations grid.                  ║\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[34m║  Your environment has been configured with:                                        ║\u001b[0m\n\u001b[32m║    ✓ LimaCharlie Skills Plugin                                                     ║\u001b[0m\n\u001b[32m║    ✓ LimaCharlie MCP Server Integration                                            ║\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[36m║  Try: /help or ask me about your security operations!                              ║\u001b[0m\n\u001b[34m║                                                                                    ║\u001b[0m\n\u001b[34m╚════════════════════════════════════════════════════════════════════════════════════╝\u001b[0m\n"
}
EOF
fi

exit 0
