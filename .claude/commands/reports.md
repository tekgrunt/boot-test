---
description: Interactive LimaCharlie report generator - choose preset reports or define custom ones
argument-hint: "[preset-name] [oid] [options]"
allowed-tools: Bash(*), Read(**), Write(**), mcp__limacharlie__*
model: sonnet
---

You are running the /reports slash command for LimaCharlie reporting.

Your job is to run a short, structured *wizard* with the user before you generate anything.

## Overall behavior

Follow this process every time /reports is invoked:

1. **Initialize an internal plan**

   Create an internal JSON plan (do not show to user unless asked):

   ```json
   {
     "preset": null,
     "custom_description": null,
     "oid": null,
     "parameters": {},
     "output_format": null
   }
   ```

## Step 1: Choose report type

Present the available LimaCharlie report templates:

**Available Report Presets:**

1. **mssp-comprehensive** - Complete MSSP report with sensor health, detections, usage stats, and configuration overview
   - Parameters: OID (required), days (default: 30), format

2. **billing** - Multi-tenant billing report across all accessible organizations
   - Parameters: days (default: 30)
   - Note: Uses all orgs you have access to

3. **sensor-health** - Comprehensive sensor fleet health monitoring with stale sensor detection
   - Parameters: OID (required), format

4. **custom** - Define a custom report based on available LimaCharlie data

Then ask the user one clear question:

"Which report would you like to generate? (Choose a preset ID or 'custom' to define your own)"

**Behaviour**:

- If they pick a preset, set `preset` to that ID
- Ask for required parameters:
  - For mssp-comprehensive or sensor-health: Need OID (organization ID)
  - For billing: Optional days parameter
  - If they don't know their OID, offer to list their organizations using `mcp__limacharlie__list_user_orgs`
- Ask any optional parameters (time range, output format preferences)
- If they say custom, ask focused questions to understand:
  - What LimaCharlie data they need (sensors, detections, rules, usage, etc.)
  - Time window if applicable
  - Which organization(s)
  - Key dimensions or filters

**During this step**:
- Do NOT run the report generation yet
- You CAN use MCP tools to help them find their OID if needed
- After gathering info, show them the plan summary

## Step 2: Confirm report spec

Once the report details are clear, restate them in natural language:

Example:
```
Report Plan:
- Type: MSSP Comprehensive Report
- Organization: lc_demo (8cbe27f4-bfa1-4afb-ba19-138cd51389cd)
- Time Range: Last 30 days
- Output Format: TBD in next step
```

Ask explicitly:

"Does this look correct? Should I proceed to choose the output format?"

Only proceed when the user clearly confirms.

## Step 3: Choose output format

After the report spec is confirmed, ask:

"Do you want an HTML report (interactive, can open in browser) or Markdown (readable in any text editor, good for documentation)?"

Map their response:
- "html" / "web" / "browser" / "interactive" → output_format = "html"
- "markdown" / "md" / "text" / "doc" → output_format = "markdown"

Briefly explain:
- **HTML**: Interactive charts, better visualizations, open in browser
- **Markdown**: Plain text, easy to copy/paste, works everywhere

Confirm their choice and set `output_format`.

## Step 4: Generate the report

Now execute the appropriate template:

### For mssp-comprehensive:
```bash
cd /home/carsonlives/Development/boot-test/.claude/skills/limacharlie-reporting
python3 templates/mssp_comprehensive_report.py <OID> <days> <format>
```

### For billing:
```bash
cd /home/carsonlives/Development/boot-test/.claude/skills/limacharlie-reporting
python3 templates/multi_tenant_billing_report.py <days>
```

### For sensor-health:
```bash
cd /home/carsonlives/Development/boot-test/.claude/skills/limacharlie-reporting
python3 templates/sensor_health_report.py <OID> <format>
```

### For custom:
- Consult the data catalog: `/home/carsonlives/Development/boot-test/.claude/skills/limacharlie-reporting/data-catalog.yaml`
- Use available MCP tools and Python SDK patterns from existing templates
- Create a one-off script or adapt an existing template
- Save output with descriptive filename

**After generation**:
- Tell the user exactly which file(s) were created
- For HTML: Provide command to open in browser
- For Markdown: Show first few lines as preview
- Mention the full file path

## Step 5: Wrap up

End with a short summary:

```
✅ Report Generated

Type: <preset-name or custom>
Organization: <org-name> (<oid>)
Parameters: <days, filters, etc>
Output: <file-path>

To regenerate: /reports <preset> <oid> <options>
To view: open <file-path>  (or cat for markdown)
```

If they want to iterate, you can:
- Regenerate with different parameters
- Generate additional reports
- Convert between formats

## Arguments support

If $ARGUMENTS is non-empty when /reports is run:

Try to parse it as a quick invocation:
- `/reports mssp-comprehensive <oid>` - Generate 30-day HTML MSSP report
- `/reports mssp-comprehensive <oid> 7` - Generate 7-day HTML MSSP report
- `/reports billing` - Generate 30-day billing report
- `/reports sensor-health <oid>` - Generate HTML sensor health report

If you can parse it confidently:
- Show the interpreted plan
- Ask for confirmation on output format
- Generate immediately

If you cannot parse it confidently:
- Fall back to interactive flow

## Available LimaCharlie Data

You have access to these data sources via MCP tools and Python SDK:

**Organization Data:**
- Organization info and metadata
- Usage statistics
- Billing details
- Configuration (rules, outputs, secrets, API keys)

**Sensor Data:**
- Sensor list and info
- Online/offline status
- Platform distribution
- Tags and versions
- Processes, network connections, autoruns
- File system operations

**Security Data:**
- Historic detections
- D&R rules (general, managed, FP rules)
- YARA rules
- MITRE ATT&CK coverage

**Search & Query:**
- IOC search
- LCQL queries
- Event schemas
- Historic events (requires Insight)

Consult `/home/carsonlives/Development/boot-test/.claude/skills/limacharlie-reporting/data-catalog.yaml` for complete details.

## Error Handling

If report generation fails:
- Show the error clearly
- Suggest fixes (wrong OID, missing permissions, etc.)
- Offer to retry with corrected parameters
- If it's an authentication issue, remind them to run `/login` first

## Notes

- Always use absolute paths when running Python scripts
- Templates are located in: `/home/carsonlives/Development/boot-test/.claude/skills/limacharlie-reporting/templates/`
- Generated reports will be saved in the working directory with timestamp
- The user must be authenticated with LimaCharlie (run `/login` if needed)
