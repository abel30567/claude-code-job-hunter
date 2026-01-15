# Job Hunter Agent

An autonomous job application system powered by Claude Code using the RALPH (Read-Act-Loop-Pause-Handoff) orchestration pattern.

## What It Does

This agent automates your job search by:

- **Discovering jobs** across LinkedIn, Indeed, Dice, ZipRecruiter, and company career portals
- **Evaluating job fit** against your criteria (roles, salary, location, tech stack)
- **Generating tailored resumes** customized for each position
- **Writing personalized cover letters** matching company culture
- **Submitting applications** to external career portals with your tailored documents
- **Tracking everything** in a SQLite database

Target: **100 applications per day** with 95% confidence autonomous operation.

---

## Required Plugins & MCP Servers

This agent requires specific Claude Code plugins and MCP servers to function. **All of these must be installed and configured before running the agent.**

### 1. Claude in Chrome Extension (REQUIRED)

Browser automation for **Easy Apply jobs and Gmail only**. Cannot upload documents.

**Installation:**
1. Install from [Chrome Web Store](https://chromewebstore.google.com/detail/claude-in-chrome/)
2. Sign in with your Anthropic account
3. The extension provides `mcp__claude-in-chrome__*` tools

**Use for:**
- LinkedIn Easy Apply
- Indeed Easy Apply
- Gmail (verification codes, notifications)
- Quick applications that don't require document uploads

**Tools provided:**
| Tool | Purpose |
|------|---------|
| `tabs_context_mcp` | Get current browser tab context |
| `tabs_create_mcp` | Create new browser tabs |
| `navigate` | Navigate to URLs |
| `read_page` | Read page accessibility tree |
| `find` | Find elements by natural language |
| `computer` | Mouse/keyboard actions, screenshots |
| `form_input` | Fill form fields |
| `javascript_tool` | Execute JavaScript on page |

**Limitation:** Cannot upload files - use Chrome DevTools MCP for applications requiring resume/cover letter uploads.

### 2. Ralph Wiggum Plugin (REQUIRED)

Enables the `/ralph-loop` command for autonomous orchestration loops. Named after [Ralph Wiggum from The Simpsons](https://awesomeclaude.ai/ralph-wiggum), embodying persistent iteration.

**Installation:**

The Ralph Wiggum plugin is an official Claude Code plugin.

**Option 1: Via Claude Code CLI (Recommended)**
```bash
# Start Claude Code
claude

# Install the plugin
/plugin install ralph-wiggum@claude-plugins-official
```

**Option 2: Via settings file**

Add to your `~/.claude/settings.json`:
```json
{
  "enabledPlugins": {
    "ralph-wiggum@claude-plugins-official": true
  }
}
```

**Prerequisites:**
- The plugin has a `jq` dependency. Install it first:
  ```bash
  # macOS
  brew install jq

  # Ubuntu/Debian
  sudo apt install jq

  # Windows: Use WSL or install jq manually
  ```

**Verify installation:**
```bash
claude
# Then type:
/ralph-loop --help
```

You should see options for `--completion-promise` and `--max-iterations`.

**What it does:**
- Runs autonomous loops with completion promises
- Uses a Stop hook to intercept exit attempts and continue iteration
- Automatically stops when completion conditions are met or max iterations reached
- Commands: `/ralph-loop` to start, `/cancel-ralph` to stop

**Safety tip:** Always set `--max-iterations` as a safety limit:
```bash
/ralph-loop "Your task" --completion-promise "DONE" --max-iterations 100
```

**More info:** [GitHub - anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/ralph-loop)

### 3. Chrome DevTools MCP (REQUIRED for External Applications)

**CRITICAL: This is the ONLY tool that can upload documents (resumes, cover letters).**

Use for ALL external applications: Greenhouse, Lever, Workday, iCIMS, company career portals, etc.

**Installation:**
Follow the [Chrome DevTools MCP setup guide](https://github.com/anthropics/claude-code/tree/main/mcp-servers/chrome-devtools)

**Use for:**
- All external job applications (Greenhouse, Lever, Workday, etc.)
- Any application requiring resume/cover letter upload
- Complex ATS form filling
- Job discovery on boards (Indeed, Dice, ZipRecruiter)

**Tools provided:**
| Tool | Purpose |
|------|---------|
| `navigate_page` | Navigate browser |
| `take_snapshot` | Get DOM with element UIDs |
| `click` | Click elements by UID |
| `fill` | Fill input fields |
| `fill_form` | Fill multiple fields |
| `upload_file` | **Upload resumes & cover letters** |
| `evaluate_script` | JavaScript injection |
| `take_screenshot` | Capture page state |

**Why it's required:** The `upload_file` tool is essential for submitting tailored resumes and cover letters to external career portals.

### 4. System Tools (REQUIRED)

**pandoc** - For PDF generation from markdown:
```bash
# macOS
brew install pandoc

# Ubuntu/Debian
sudo apt install pandoc

# Windows
choco install pandoc
```

**SQLite3** - For application tracking (usually pre-installed):
```bash
# Verify installation
sqlite3 --version
```

### Plugin Configuration Summary

| Plugin/Tool | Required | Purpose |
|-------------|----------|---------|
| Claude in Chrome | **Yes** | Easy Apply, Gmail (no document upload) |
| Chrome DevTools MCP | **Yes** | External applications, **document uploads** |
| Ralph Wiggum (`ralph-wiggum@claude-plugins-official`) | **Yes** | Autonomous loop orchestration (`/ralph-loop`) |
| jq | **Yes** | Dependency for Ralph Wiggum plugin |
| pandoc | **Yes** | PDF resume/cover letter generation |
| SQLite3 | **Yes** | Application database |

**Important:** Chrome DevTools MCP is now **required** (not just recommended) because it's the only tool that can upload tailored resumes and cover letters to external job portals.

---

## Prerequisites

- [Claude Code CLI](https://claude.ai/claude-code) installed and configured
- [Claude in Chrome extension](https://chromewebstore.google.com/detail/claude-in-chrome/) for browser automation
- Chrome browser
- [pandoc](https://pandoc.org/installing.html) for PDF generation
- SQLite3 (usually pre-installed on macOS/Linux)

## Quick Start

### 1. Clone and Setup

```bash
git clone https://github.com/YOUR_USERNAME/job-hunter-agent.git
cd job-hunter-agent
chmod +x scripts/setup.sh
./scripts/setup.sh
```

### 2. Configure Your Profile

Edit the following files with your information:

**`CLAUDE.md`** - Update the User Profile section:
```yaml
name: Your Name
email: your.email@example.com
phone: (555) 123-4567
websites:
  portfolio: https://yourportfolio.com
linkedin: https://linkedin.com/in/yourprofile
github: https://github.com/yourusername
location: Your City, State
citizenship: US Citizen  # or your status
```

**`templates/questionnaire_answers.yaml`** - Fill in your personal info and standard answers

**`templates/resume_base.md`** - Replace with your resume content

**`templates/cover_letter_base.md`** - Customize the talking points for your experience

**`config/credentials.json`** - Add your job platform passwords:
```json
{
  "system": {
    "linkedin": { "email": "you@email.com", "password": "YOUR_PASSWORD" },
    "indeed": { "email": "you@email.com", "password": "YOUR_PASSWORD" }
  }
}
```

### 3. Install Claude in Chrome Extension

1. Install the [Claude in Chrome extension](https://chromewebstore.google.com/detail/claude-in-chrome/)
2. Sign in with your Anthropic account
3. The extension enables browser automation for job applications

### 4. Start the Agent

```bash
cd job-hunter-agent
claude
```

Then run the RALPH loop (copy from `prompts/ralph-loop.md`):

```
/ralph-loop "You are the Job Hunter Orchestrator..."
```

Or for a quick test (5 jobs):

```
/ralph-loop "Test run: Find and apply to 5 matching jobs..."
```

## Architecture

```
                    ORCHESTRATOR (Claude Code)
                           │
         ┌─────────────────┼─────────────────┐
         ▼                 ▼                 ▼
    SUBAGENTS         BROWSER TOOLS     DATA LAYER
    ─────────         ─────────────     ──────────
    Scout             Chrome Ext        SQLite DB
    Analyzer          DevTools MCP      State JSON
    Resume Tailor     JavaScript        Credentials
    Cover Letter
    Application
    Account Mgr
    Email
```

### Key Concepts

**RALPH Pattern**: Read-Act-Loop-Pause-Handoff orchestration for autonomous operation

**Browser Tool Duality** (CRITICAL):
- `mcp__claude-in-chrome__*` - **Easy Apply ONLY** (LinkedIn/Indeed Easy Apply, Gmail)
  - Cannot upload documents
  - Uses saved profile resume
- `mcp__chrome-devtools__*` - **External Applications** (Greenhouse, Lever, Workday, all portals)
  - **REQUIRED for document uploads**
  - Uploads tailored resume + cover letter PDFs

**Document Generation**:
- Markdown templates → Tailored content → PDF via pandoc → Upload via Chrome DevTools

**Plus-Addressed Emails**:
- `you+anthropic@email.com` for Anthropic applications
- Enables tracking and filtering of responses

## File Structure

```
job-hunter-agent/
├── .claude/                     # Claude Code configuration
│   ├── agents/                  # Subagent definitions
│   │   ├── job-scout.md         # Job discovery agent
│   │   ├── job-fit-analyzer.md  # Fit scoring agent
│   │   ├── resume-tailor.md     # Resume customization agent
│   │   ├── cover-letter-writer.md
│   │   ├── application-submitter.md
│   │   ├── account-manager.md
│   │   └── email-notifier.md
│   ├── hooks/                   # Event hooks
│   │   ├── hooks.json           # Hook configuration
│   │   └── post-compact-hook.sh # Context recovery hook
│   ├── ralph-loop.local.md      # RALPH loop state
│   └── settings.local.json      # Local settings
├── CLAUDE.md                    # Main orchestration instructions
├── config/
│   ├── credentials.json         # Your credentials (gitignored)
│   └── credentials.template.json
├── data/
│   └── applications.db          # SQLite tracking database
├── docs/                        # Agent documentation
├── output/
│   ├── resumes/                 # Generated tailored resumes
│   └── cover_letters/           # Generated cover letters
├── prompts/
│   ├── ralph-loop.md            # Production run command
│   └── ralph-quick.md           # Quick test command
├── schemas/
│   └── database.sql             # Database schema
├── scripts/
│   └── setup.sh                 # Setup script
├── state/
│   └── ralph-state.json         # Session state
└── templates/
    ├── resume_base.md           # Your base resume
    ├── cover_letter_base.md     # Cover letter template
    └── questionnaire_answers.yaml
```

### The `.claude/` Directory

This directory contains Claude Code-specific configuration:

**`agents/`** - Subagent definitions that the orchestrator can spawn using the Task tool. Each agent has:
- A name and description for the Task tool
- Model preference (haiku for fast, sonnet/opus for complex)
- Specialized instructions for that task

**`hooks/`** - Event hooks that run on specific triggers:
- `post-compact-hook.sh` - Reminds agent to read CLAUDE.md after context compaction

**`ralph-loop.local.md`** - State file for the RALPH loop:
- Tracks iteration count
- Stores completion promise conditions
- Maintains loop state across sessions

**`settings.local.json`** - Local Claude Code settings for this project

## Configuration

### Target Criteria (in CLAUDE.md)

```yaml
roles:
  priority_1:
    - "AI Engineer"
    - "Your Target Role"
  priority_2:
    - "Related Role"
    - "Backup Role"

salary:
  remote_minimum: 120000
  hybrid_minimum: 150000

location_preferences:
  - "Remote"
  - "Your City (hybrid)"

must_have_keywords:
  - "React"
  - "TypeScript"
  - "Your Skills"

disqualify_keywords:
  - "Technology You Don't Want"
  - "clearance required"
```

### Supported ATS Platforms

| Platform | Domain | Status |
|----------|--------|--------|
| Greenhouse | boards.greenhouse.io | Supported |
| Lever | lever.co | Supported |
| Workday | *.myworkdayjobs.com | Supported |
| iCIMS | careers.icims.com | Supported |
| SmartRecruiters | jobs.smartrecruiters.com | Supported |
| Workable | jobs.workable.com | Supported |
| Ashby | jobs.ashbyhq.com | Supported |
| Jobvite | jobvite.com | Supported |
| Oracle Taleo | fa.ocs.oraclecloud.com | Supported |
| ADP | jobs.adp.com | Supported |

## Important Notes

### Dual Application Strategy

This agent uses **both** Easy Apply and External Applications:

| Strategy | Tool | Documents | Purpose |
|----------|------|-----------|---------|
| Easy Apply | Chrome Extension | Saved resume only | Volume - cast wide net |
| External Apps | Chrome DevTools | Tailored PDF uploads | Quality - higher response rate |

**Easy Apply (Volume):**
- Uses Chrome Extension
- LinkedIn/Indeed Easy Apply
- Cannot upload tailored documents
- Quick applications for broad coverage

**External Applications (Quality):**
- Uses Chrome DevTools MCP
- Greenhouse, Lever, Workday, all company portals
- Uploads tailored resume + cover letter PDFs
- **Primary strategy** - better response rates

### Confidence Protocol

The agent operates at 95% confidence threshold:
- **>= 95%**: Proceeds autonomously
- **< 95%**: Skips job and logs reason

No human intervention required during runs.

### Daily Limits

- Default: 100 applications per day
- Configurable in `CLAUDE.md`
- Respects platform rate limits

## Customization

### Adding New ATS Patterns

When the agent encounters friction with a new ATS, it learns patterns and appends them to `CLAUDE.md`. Example:

```javascript
// Pattern: Workday Country Dropdowns
() => {
  const dropdown = document.querySelector('[data-automation-id="countryDropdown"]');
  dropdown.value = 'United States of America';
  dropdown.dispatchEvent(new Event('change', { bubbles: true }));
}
```

### Subagent Grading

The orchestrator grades subagent performance:
- **A**: 95%+ success, <5% escalations
- **B**: 85%+ success, <15% escalations
- **C**: 70%+ success, <25% escalations
- **D/F**: Below thresholds, needs improvement

Grades are tracked in `state/subagent-grades.json` and fed back to improve performance.

## Verifying Your Setup

Before running the agent, verify all components are working:

### 1. Check Claude Code
```bash
claude --version
```

### 2. Check Claude in Chrome Extension
```bash
# Start Claude Code in the project directory
cd job-hunter-agent
claude

# Then test browser tools
> Call mcp__claude-in-chrome__tabs_context_mcp to verify extension is connected
```

### 3. Check Ralph Wiggum Plugin
```bash
# Check if enabled in settings
cat ~/.claude/settings.json | grep ralph-wiggum

# Or in Claude Code, try the command
claude
/ralph-loop --help
```

Expected output should show options like `--completion-promise` and `--max-iterations`.

**Note:** Also verify `jq` is installed (required dependency):
```bash
jq --version
```

### 4. Check pandoc
```bash
pandoc --version
```

### 5. Check SQLite
```bash
sqlite3 --version
```

### 6. Test Database
```bash
sqlite3 data/applications.db "SELECT COUNT(*) FROM applications;"
```

---

## Troubleshooting

### Browser Extension Not Responding

1. Refresh the Chrome extension
2. Restart Claude Code
3. Call `tabs_context_mcp` to re-establish context
4. Make sure Chrome is running with the extension enabled

### Ralph Loop Not Available

If `/ralph-loop` command is not recognized:

1. **Check if plugin is installed:**
   ```bash
   cat ~/.claude/settings.json | grep ralph-wiggum
   ```

2. **Install the plugin:**
   ```bash
   claude
   /plugin install ralph-wiggum@claude-plugins-official
   ```

3. **Install jq dependency** (required):
   ```bash
   # macOS
   brew install jq

   # Ubuntu
   sudo apt install jq
   ```

4. **Restart Claude Code** after installing

5. **Verify it works:**
   ```bash
   claude
   /ralph-loop --help
   ```

If still not working, manually add to `~/.claude/settings.json`:
```json
{
  "enabledPlugins": {
    "ralph-wiggum@claude-plugins-official": true
  }
}
```

**To stop a running loop:** Use `/cancel-ralph` command.

### PDF Generation Failing

Ensure pandoc is installed:
```bash
# macOS
brew install pandoc

# Ubuntu
sudo apt install pandoc
```

Also install a LaTeX engine for better PDF output:
```bash
# macOS
brew install --cask mactex-no-gui

# Ubuntu
sudo apt install texlive-xetex
```

### Rate Limited

The agent automatically backs off and tries other platforms. Check `state/ralph-state.json` for rate limit status.

### Context Compaction Issues

If the agent loses context after a long session:
1. The post-compact hook should remind it to read CLAUDE.md
2. Manually tell it: "Read CLAUDE.md to restore context"
3. Check `.claude/hooks/post-compact-hook.sh` is executable

## Security

- **Credentials**: Never committed to git (in `.gitignore`)
- **Database**: Contains application history, keep private
- **Output Files**: Your tailored resumes/cover letters, keep private

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

MIT License - See LICENSE file

## Acknowledgments

Built with:
- [Claude Code](https://claude.ai/claude-code) by Anthropic
- [Claude in Chrome](https://chromewebstore.google.com/detail/claude-in-chrome/) extension
- RALPH orchestration pattern
