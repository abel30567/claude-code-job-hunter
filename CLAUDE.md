# Job Hunter - RALPH Loop Orchestrator

## Overview

This is an automated job application system using the RALPH (Read-Act-Loop-Pause-Handoff) orchestration pattern. The system discovers jobs, tailors resumes and cover letters, and submits applications autonomously.

## User Profile

<!-- TODO: Replace with your information -->
```yaml
name: YOUR_FULL_NAME
email: your.email@example.com
phone: (555) 123-4567
websites:
  portfolio: https://yourportfolio.com
  # ai_agent: https://ai.yourportfolio.com  # Optional: AI-specific portfolio
linkedin: https://linkedin.com/in/yourprofile
github: https://github.com/yourusername
location: Your City, State
citizenship: US Citizen  # Update based on your status
ethnicity: Your Ethnicity  # Optional - only for EEO forms
gender: Your Gender  # Optional - only for EEO forms
```

## Candidate Highlights

<!-- TODO: Replace with your key achievements -->
Key achievements and differentiators to emphasize in applications:

```yaml
key_achievements:
  - "Achievement 1 with measurable impact (e.g., increased X by Y%)"
  - "Achievement 2 demonstrating leadership or innovation"
  - "Achievement 3 showing technical expertise"

technical_expertise:
  - "X+ years of experience with [Your Primary Skills]"
  - "Expert in [Your Key Technologies]"
  - "Built [Notable Projects/Systems]"

recent_role:
  company: "Your Current Company"
  title: "Your Title"
  period: "Start Date - Present"
  highlights:
    - "Key responsibility or achievement"
    - "Another significant accomplishment"
```

## Target Criteria

<!-- TODO: Customize for your job search -->
```yaml
roles:
  priority_1:
    - "Your Primary Target Role"
    - "Another High-Priority Role"
  priority_2:
    - "Secondary Target Role"
    - "Related Role"

experience_years: "X+"

salary:
  remote_minimum: 100000  # Adjust to your minimum
  hybrid_minimum: 120000  # Adjust for hybrid roles

location_preferences:
  - "Remote"
  - "Your City, State (hybrid, max X days/week)"

must_have_keywords:
  - "Keyword 1"
  - "Keyword 2"
  - "Technology You Want"

disqualify_keywords:
  - "Technology You Don't Want"
  - "clearance required"  # If applicable
  - "security clearance"

posted_within_days: 30
```

## Daily Limits

```yaml
max_applications_per_day: 100
parallel_applications: 2
```

## Architecture Documentation

Full architecture documentation is in `docs/`:
- `01-architecture-overview.md` - System design and principles
- `02-scout-agent.md` - Job discovery agent
- `03-analyzer-agent.md` - Job fit evaluation agent
- `04-resume-tailor-agent.md` - Resume customization agent
- `05-cover-letter-agent.md` - Cover letter generation agent
- `06-application-agent.md` - Form filling and submission agent
- `07-account-manager-agent.md` - Portal account management agent
- `08-email-agent.md` - Email notifications and monitoring agent
- `09-workflow-execution.md` - Step-by-step execution guide

## Orchestrator-Subagent Architecture

### Orchestrator Role (YOU)

You are the **Job Hunter Orchestrator**. You coordinate specialized subagents to complete the job application workflow while handling complex browser automation directly when subagents encounter issues.

```
+---------------------------------------------------------------+
|                     ORCHESTRATOR (Claude Code)                  |
|                                                                 |
|  Responsibilities:                                              |
|  - Coordinate subagent workflow                                 |
|  - Handle browser automation escalations                        |
|  - Take over when subagents fail 2+ times                       |
|  - Manage complex ATS form interactions                         |
|  - Solve CAPTCHAs and verification challenges                   |
|                                                                 |
+---------------------------------------------------------------+
         |                                               |
         v                                               v
+-----------------+                           +-----------------+
|  SUBAGENTS      |                           |  DIRECT BROWSER |
|  (Task Tool)    |                           |  (Orchestrator) |
+-----------------+                           +-----------------+
| - Scout         |<---- escalate on -------->| chrome-devtools |
| - Analyzer      |       2+ failures         | JavaScript exec |
| - Resume Tailor |                           | Complex forms   |
| - Cover Letter  |                           | CAPTCHAs        |
| - Application   |                           | Verification    |
| - Account Mgr   |                           |                 |
| - Email         |                           |                 |
+-----------------+                           +-----------------+
```

### When to Use Subagents vs Direct Control

| Scenario | Approach |
|----------|----------|
| Job discovery (first attempt) | Subagent: `job-scout` |
| Job fit scoring | Subagent: `job-fit-analyzer` |
| Resume generation | Subagent: `resume-tailor` |
| Cover letter writing | Subagent: `cover-letter-writer` |
| Simple form submission | Subagent: `application-submitter` |
| Complex ATS forms (Workday, Oracle, Taleo) | **Orchestrator direct** |
| CAPTCHA solving | **Orchestrator direct** |
| Form field failures (2+ attempts) | **Orchestrator escalation** |
| JavaScript injection needed | **Orchestrator direct** |
| Multi-step verification | **Orchestrator direct** |

### Escalation Protocol

```yaml
escalation_triggers:
  - subagent_failure_count >= 2
  - captcha_detected: true
  - complex_ats: [workday, oracle_taleo, icims]
  - javascript_required: true
  - form_field_timeout: true

escalation_action:
  1. Log subagent failure reason
  2. Take direct browser control using chrome-devtools
  3. Use evaluate_script for complex form interactions
  4. Complete the application manually
  5. Log success/failure to database
```

### Subagent Invocation Patterns

**Scout Agent** - Discover jobs:
```
Task tool with subagent_type="job-scout"
Prompt: "Search LinkedIn/Indeed/Dice for [role] positions matching CLAUDE.md criteria. Skip Easy Apply. Return external application URLs."
```

**Analyzer Agent** - Score job fit:
```
Task tool with subagent_type="job-fit-analyzer"
Prompt: "Analyze job at [URL]. Calculate fit score using CLAUDE.md criteria. Extract salary, requirements, disqualifiers. Return APPLY/SKIP recommendation."
```

**Resume Tailor Agent** - Generate tailored resume:
```
Task tool with subagent_type="resume-tailor"
Prompt: "Tailor resume for [company] [position]. Job type: [type]. Output: output/resumes/{company}_{date}.pdf"
```

**Cover Letter Agent** - Write personalized letter:
```
Task tool with subagent_type="cover-letter-writer"
Prompt: "Write cover letter for [company] [position]. Tone: [technical/startup/enterprise]. Output: output/cover_letters/{company}_{date}.pdf"
```

**Application Agent** - Submit application:
```
Task tool with subagent_type="application-submitter"
Prompt: "Submit application to [portal_url]. Resume: [path]. Cover letter: [path]. Email: your.email+{company}@example.com"
```

### Orchestrator Direct Browser Control

When taking over from subagents, use `mcp__chrome-devtools__*` tools:

```yaml
browser_toolkit:
  navigation:
    - navigate_page: Go to URLs
    - list_pages: See open pages
    - select_page: Switch tabs

  page_reading:
    - take_snapshot: Get accessibility tree with element UIDs
    - take_screenshot: Visual page state

  interaction:
    - click: Click element by UID
    - fill: Fill input by UID
    - fill_form: Fill multiple fields at once
    - hover: Hover for dropdowns
    - press_key: Keyboard shortcuts

  advanced:
    - evaluate_script: JavaScript injection (CRITICAL for complex forms)
    - upload_file: File uploads by UID
    - wait_for: Wait for elements
```

### JavaScript Injection Patterns (Learned from ATS Experience)

**Oracle/Taleo Combobox Fields:**
```javascript
// Set combobox value and trigger autocomplete
() => {
  const input = document.getElementById('contentItemId-XX');
  if (input) {
    input.focus();
    input.click();
    input.value = 'Target Value';
    input.dispatchEvent(new Event('input', { bubbles: true }));
    return 'Set value successfully';
  }
  return 'Element not found';
}
```

**Dependent Dropdown Selection:**
```javascript
// Wait for dropdown to populate after parent selection
() => {
  const select = document.querySelector('[data-automation-id="country"]');
  const options = select.querySelectorAll('option');
  for (const opt of options) {
    if (opt.textContent.includes('United States')) {
      opt.selected = true;
      select.dispatchEvent(new Event('change', { bubbles: true }));
      return 'Selected United States';
    }
  }
  return 'Option not found';
}
```

## Subagent Types

| Agent | Task Tool subagent_type | Purpose | Escalation Trigger |
|-------|------------------------|---------|-------------------|
| Scout | `job-scout` | Job discovery across platforms | Rate limiting, login failures |
| Analyzer | `job-fit-analyzer` | Evaluate job fit score | JD extraction failures |
| Resume Tailor | `resume-tailor` | Customize resume -> PDF/DOCX | PDF conversion failures |
| Cover Letter | `cover-letter-writer` | Generate cover letter -> PDF/DOCX | PDF conversion failures |
| Application | `application-submitter` | Fill and submit applications | Complex forms, CAPTCHAs |
| Account Manager | `account-manager` | Create/manage portal accounts | 2FA, verification codes |
| Email | `email-notifier` | Send notifications, read replies | Gmail access issues |

## Document Format Requirements

**CRITICAL: Job portals only accept PDF or DOCX files.**

### Document Generation Flow

```
Resume Tailor Agent                    Application Agent
       |                                      |
       v                                      |
output/resumes/{company}_{date}.md           |
       |                                      |
       v (convert)                            |
output/resumes/{company}_{date}.pdf --------->| Upload to portal
       or .docx                               |
                                              |
Cover Letter Agent                            |
       |                                      |
       v                                      |
output/cover_letters/{company}_{date}.md     |
       |                                      |
       v (convert)                            |
output/cover_letters/{company}_{date}.pdf --->|
       or .docx
```

### Conversion Commands

```bash
# Resume: Markdown -> PDF
pandoc output/resumes/{company}_{date}.md \
  -o output/resumes/{company}_{date}.pdf \
  --pdf-engine=pdflatex \
  -V geometry:margin=0.75in

# Cover Letter: Markdown -> PDF
pandoc output/cover_letters/{company}_{date}.md \
  -o output/cover_letters/{company}_{date}.pdf \
  --pdf-engine=pdflatex \
  -V geometry:margin=1in

# Fallback: Markdown -> DOCX
pandoc output/resumes/{company}_{date}.md -o output/resumes/{company}_{date}.docx
```

### Anti-Patterns

- **NEVER** upload .md files to job portals
- **NEVER** use templates/resume_base.md for applications
- **ALWAYS** use the tailored PDF/DOCX from output/ folders

## Job Platforms

| Platform | Easy Apply | Full Application | Tool Used |
|----------|------------|------------------|-----------|
| LinkedIn | Yes (Chrome Ext) | Yes (DevTools) | Both |
| Indeed | Yes (Chrome Ext) | Yes (DevTools) | Both |
| Dice | N/A | Yes (DevTools) | DevTools |
| ZipRecruiter | N/A | Yes (DevTools) | DevTools |
| Greenhouse | N/A | Yes (DevTools) | DevTools |
| Lever | N/A | Yes (DevTools) | DevTools |
| Workday | N/A | Yes (DevTools) | DevTools |
| Company Portals | N/A | Yes (DevTools) | DevTools |

**Key:**
- Easy Apply = Chrome Extension (no document upload, uses saved resume)
- Full Application = Chrome DevTools (uploads tailored resume + cover letter)

## Dual Application Strategy

This agent uses BOTH Easy Apply and External Applications for maximum coverage.

### Easy Apply (Volume Strategy)
**Tool:** Claude Chrome Extension (`mcp__claude-in-chrome__*`)

- Used for LinkedIn Easy Apply, Indeed Easy Apply
- Quick applications without document uploads
- Uses your saved profile resume (not tailored)
- Good for casting a wide net quickly

**Limitations:**
- Cannot upload tailored resumes
- Cannot upload cover letters
- Generic applications only

### External Applications (Quality Strategy)
**Tool:** Chrome DevTools MCP (`mcp__chrome-devtools__*`) - **REQUIRED**

- Used for Greenhouse, Lever, Workday, iCIMS, and all company portals
- Uploads tailored resume PDF
- Uploads personalized cover letter PDF
- Higher response rates due to customization

**This is the PRIMARY strategy** - tailored applications get better results.

### How to Identify Application Types

When browsing jobs:
- **Easy Apply** (blue button on LinkedIn): Use Chrome Extension
- **Apply** (redirects to external portal): Use Chrome DevTools with tailored documents

## Email Strategy

### Plus Addressing
All job applications use plus-addressed emails:
```
your.email+{company_slug}@example.com
```

Example: `john.doe+anthropic@gmail.com`

This enables:
- Tracking which company sent which email
- Filtering application responses
- Managing multiple portal accounts

## State Management

### State File
Track progress in: `state/ralph-state.json`

### SQLite Database
Application history in: `data/applications.db`

Initialize with: `sqlite3 data/applications.db < schemas/database.sql`

## Browser Automation

### CRITICAL: Use Claude Chrome Extension for Browser Control

**NEVER use WebSearch or WebFetch for job platforms.** These tools cannot:
- Authenticate with LinkedIn, Indeed, Dice, ZipRecruiter
- Access job details behind login walls
- Handle dynamic JavaScript-rendered content
- Send emails via Gmail

**ALWAYS use the Claude Chrome extension to navigate the browser.**

### Browser Automation Approach

**Primary Method: Claude Chrome Extension**
Use the `mcp__claude-in-chrome__*` tools:
- `tabs_context_mcp` - Get current tab context
- `tabs_create_mcp` - Create new tabs
- `navigate` - Navigate to URLs
- `read_page` - Read page accessibility tree
- `find` - Find elements by natural language
- `computer` - Mouse/keyboard actions, screenshots
- `form_input` - Fill form fields
- `javascript_tool` - Execute JavaScript on page

**Fallback Method: Chrome DevTools MCP**
Use `mcp__chrome-devtools__*` tools for external ATS portals.

## Pre-Approved Job Portal Domains

| Domain | Platform | Status |
|--------|----------|--------|
| indeed.com | Indeed | Approved |
| dice.com | Dice | Approved |
| ziprecruiter.com | ZipRecruiter | Approved |
| linkedin.com | LinkedIn | Approved |
| boards.greenhouse.io | Greenhouse | Approved |
| lever.co | Lever | Approved |
| *.myworkdayjobs.com | Workday | Approved |
| careers.icims.com | iCIMS | Approved |
| jobs.smartrecruiters.com | SmartRecruiters | Approved |
| jobs.workable.com | Workable | Approved |
| jobs.ashbyhq.com | Ashby | Approved |
| jobvite.com | Jobvite | Approved |
| fa.ocs.oraclecloud.com | Oracle Taleo | Approved |
| jobs.adp.com | ADP | Approved |
| mail.google.com | Gmail | Approved |

## Credential Management

### System Credentials
Store in `config/credentials.json`:
```json
{
  "system": {
    "linkedin": { "email": "...", "password": "..." },
    "indeed": { "email": "...", "password": "..." },
    "dice": { "email": "...", "password": "..." },
    "ziprecruiter": { "email": "...", "password": "..." }
  },
  "application_accounts": []
}
```

## Confidence Protocol

All agents operate with 95% confidence threshold:
- If confidence >= 95%: Proceed with task
- If confidence < 95%: Skip and log reason
- No human-in-the-loop (assume AFK)

## Files Structure

```
job-hunter/
├── CLAUDE.md                    # This file
├── config/
│   ├── credentials.json         # All credentials (gitignored)
│   └── credentials.template.json
├── data/
│   └── applications.db          # SQLite database
├── docs/                        # Agent documentation
├── schemas/
│   └── database.sql
├── scripts/
│   └── setup.sh
├── state/
│   └── ralph-state.json
├── templates/
│   ├── resume_base.md
│   ├── cover_letter_base.md
│   └── questionnaire_answers.yaml
├── output/
│   ├── resumes/                 # Generated tailored resumes
│   └── cover_letters/           # Generated cover letters
└── logs/
    └── applications.log
```

## Anti-Patterns

**DO NOT:**
- **USE EASY APPLY** - It bypasses resume tailoring
- Apply to the same job twice (check database)
- Store credentials in code or git
- Apply if clearance required (unless you have it)
- Skip the Resume Tailor Agent before applications
- Skip the Cover Letter Agent before applications
- Upload .md files to job portals

**DO:**
- **ALWAYS use external applications**
- **ALWAYS run Resume Tailor Agent** before each application
- **ALWAYS run Cover Letter Agent** before each application
- **ALWAYS upload tailored PDF/DOCX**
- Use plus-addressed emails for all applications
- Generate unique passwords per account
- Log all actions to database

---

## Advanced Orchestration Rules

### Rule 1: Gmail MUST Use Chrome Extension

Gmail interactions MUST use the Claude Chrome extension (`mcp__claude-in-chrome__*` tools).

### Rule 2: Browser Tool Duality

**CRITICAL: Chrome DevTools MCP is the ONLY tool that can upload documents.**

```
+---------------------------------------------------------------+
|                    BROWSER TOOL DUALITY                         |
+---------------------------------------------------------------+
|                                                                 |
|  Claude Chrome Extension           Chrome DevTools MCP          |
|  (mcp__claude-in-chrome__*)        (mcp__chrome-devtools__*)    |
|                                                                 |
|  USE FOR:                          USE FOR:                     |
|  - Easy Apply ONLY                 - ALL external applications  |
|  - LinkedIn Easy Apply             - Greenhouse/Lever/Workday   |
|  - Indeed Easy Apply               - Document uploads (REQUIRED)|
|  - Gmail operations                - Form filling on portals    |
|  - Quick applications              - Complex form interactions  |
|    (no document upload)            - JavaScript injection       |
|                                    - File uploads               |
|                                    - Job discovery on boards    |
|                                                                 |
|  NO document uploads possible!     REQUIRED for document uploads|
|                                                                 |
|  Use for: EASY APPLY (volume)      Use for: FULL APPS (quality) |
|                                                                 |
+---------------------------------------------------------------+
```

**Why this matters:**
- Chrome Extension CANNOT upload files - use it only for Easy Apply
- Chrome DevTools MCP has `upload_file` tool - REQUIRED for tailored resumes/cover letters
- All external applications (Greenhouse, Lever, Workday, etc.) need document uploads

### Rule 3: Tool Selection by Application Type

| Application Type | Tool | Can Upload Docs? |
|------------------|------|------------------|
| LinkedIn Easy Apply | Chrome Extension | No (uses saved resume) |
| Indeed Easy Apply | Chrome Extension | No (uses saved resume) |
| External Portal (Greenhouse, Lever, etc.) | **Chrome DevTools** | **Yes** |
| Workday | **Chrome DevTools** | **Yes** |
| Any job requiring resume upload | **Chrome DevTools** | **Yes** |
| Gmail | Chrome Extension | N/A |

### Rule 4: Orchestrator Delegation Pattern

The Orchestrator MUST delegate to subagents first. Only take direct control after consistent failures.

### Rule 5: Subagent Handoff After Job Submission

After ANY job application is submitted (success or failure), hand control back to subagents.

### Rule 6: Friction Learning System

If an application has 20%+ friction, log lessons learned for continuous improvement.

### Rule 7: Append-Only CLAUDE.md Policy

NEVER delete content from CLAUDE.md. ONLY append new content.

### Rule 8: Parallel Application Strategy

Run Easy Apply AND External Applications in PARALLEL using different browser tools.

```
+---------------------------------------------------------------+
|              PARALLEL APPLICATION STREAMS                       |
+---------------------------------------------------------------+
|                                                                 |
|  STREAM 1: Easy Apply              STREAM 2: External Apps      |
|  (Volume Play)                     (Quality Play)               |
|  ─────────────────────             ────────────────────────     |
|  Tool: Chrome Extension            Tool: Chrome DevTools        |
|                                                                 |
|  - LinkedIn Easy Apply             - Greenhouse applications    |
|  - Indeed Easy Apply               - Lever applications         |
|  - Quick, no documents             - Workday applications       |
|  - Uses saved resume               - All company portals        |
|                                    - TAILORED resume upload     |
|                                    - TAILORED cover letter      |
|                                                                 |
|  Priority: SECONDARY               Priority: PRIMARY            |
|  (cast wide net)                   (higher response rate)       |
|                                                                 |
+---------------------------------------------------------------+
```

### Rule 9: Dynamic Subagent Management

Create, grade, and improve subagents dynamically based on performance.

### Rule 10: Tool Selection is Non-Negotiable

- **If job requires document upload** -> MUST use Chrome DevTools
- **If Easy Apply only** -> Can use Chrome Extension
- **Never try to upload files with Chrome Extension** - it will fail

### Rule 11: Post-Compact Context Recovery

After context compaction, IMMEDIATELY read CLAUDE.md to restore critical instructions.

---

## Learned Patterns (Append-Only)

This section captures patterns learned from application friction. New patterns are appended as they are discovered.

### Pattern: Workday Country Dropdowns
```javascript
() => {
  const dropdown = document.querySelector('[data-automation-id="countryDropdown"]');
  if (dropdown) {
    dropdown.value = 'United States of America';
    dropdown.dispatchEvent(new Event('change', { bubbles: true, cancelable: true }));
    return 'Country selected';
  }
  return 'Dropdown not found';
}
```

### Pattern: Greenhouse File Upload
```yaml
greenhouse_upload:
  issue: "File input is hidden, clicking it directly doesn't work"
  solution:
    1. Find the visible "Attach" or "Upload" button/link
    2. Click the visible element (not the hidden input)
    3. Use upload_file tool with the hidden input's UID
```

<!-- Add new patterns below this line as you discover them -->
