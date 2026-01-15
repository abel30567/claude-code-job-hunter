# Job Hunter Architecture Overview

## Executive Summary

This architecture defines a **RALPH-loop orchestrated, multi-agent job application workflow** for autonomous job discovery and application submission. The system operates without human intervention, targeting 100 applications per day across LinkedIn, Indeed, Dice, ZipRecruiter, and company career portals.

## Core Principles

### 1. Context Window Preservation
The main Claude Code agent (Orchestrator) has a 200k token limit. To preserve this:
- Orchestrator **only orchestrates** - does not perform tool-heavy operations directly
- Subagents perform all browser automation, form filling, and file operations
- Subagents return **summaries** (not full details) to orchestrator
- State is persisted to JSON and SQLite for cross-session continuity

### 2. Confidence-Based Operation (No Human-in-the-Loop)
All agents operate with a **95% confidence threshold**:
- If confidence >= 95%: Proceed with task
- If confidence < 95%: **Skip job and log reason** (do NOT ask user)
- User is assumed AFK - no email notifications for decisions

### 3. Plus-Addressed Email Tracking
All applications use:
```
your.email+{company_slug}@example.com
```

This enables automatic categorization of responses without manual filtering.

### 4. Dual Application Strategy
- **Easy Apply** (LinkedIn, Indeed): Volume play using Chrome Extension (no document uploads)
- **External Applications** (Greenhouse, Lever, Workday, portals): Quality play using Chrome DevTools (tailored documents uploaded)

---

## Architecture Diagram

```
+---------------------------------------------------------------------+
|                     RALPH LOOP (Orchestrator)                        |
|  +---------------------------------------------------------------+  |
|  |  /ralph-loop -> Orchestrator -> State Check -> Agent Dispatch |  |
|  +---------------------------------------------------------------+  |
|                              |                                       |
|                              v                                       |
|  +---------------------------------------------------------------+  |
|  |                    ORCHESTRATOR AGENT                          |  |
|  |  - Reads state/ralph-state.json                                |  |
|  |  - Queries data/applications.db for duplicates                 |  |
|  |  - Dispatches to functional subagents                          |  |
|  |  - Tracks daily application count                              |  |
|  |  - Triggers email notifications                                |  |
|  +---------------------------------------------------------------+  |
|                              |                                       |
|    +--------+--------+-------+-------+--------+--------+-------+    |
|    v        v        v       v       v        v        v       v    |
| +------+ +------+ +------+ +------+ +------+ +------+ +------+      |
| |SCOUT | |ANALY | |RESUME| |COVER | |APPLI | |ACCT  | |EMAIL |      |
| |AGENT | |ZER   | |TAILOR| |LETTER| |CATION| |MANAG | |AGENT |      |
| +------+ +------+ +------+ +------+ +------+ +------+ +------+      |
|                              |                                       |
|                              v                                       |
|  +---------------------------------------------------------------+  |
|  |                     DATA LAYER                                 |  |
|  |  +---------------+  +---------------+  +---------------+       |  |
|  |  |ralph-state.json| |applications.db| |credentials.json|       |  |
|  |  +---------------+  +---------------+  +---------------+       |  |
|  +---------------------------------------------------------------+  |
+---------------------------------------------------------------------+
```

---

## Subagent Responsibilities

### Scout Agent
**Purpose**: Discover jobs across platforms
**Tools**: Browser (via Chrome extension)
**Platforms**: LinkedIn, Indeed, Dice, ZipRecruiter
**Returns**: List of job URLs with basic metadata

### Analyzer Agent
**Purpose**: Evaluate job fit and extract details
**Tools**: Web Fetch, Read
**Returns**: Fit score (0-100), salary info, requirements, disqualification flags

### Resume Tailor Agent
**Purpose**: Customize resume for specific job
**Tools**: Read, Write, pandoc
**Returns**: Path to tailored resume file (PDF/DOCX)

### Cover Letter Agent
**Purpose**: Generate personalized cover letter
**Tools**: Read, Write, pandoc
**Returns**: Cover letter content and file path

### Application Agent
**Purpose**: Fill and submit applications
**Tools**: Browser (Chrome DevTools), Form automation
**Returns**: Application status (submitted, failed, requires_account)

### Account Manager Agent
**Purpose**: Create and manage career portal accounts
**Tools**: Browser, Password generation
**Returns**: Account credentials, stored to credentials.json

### Email Agent
**Purpose**: Send notifications and monitor replies
**Tools**: Browser (Gmail via Chrome extension)
**Returns**: Email send status, unread reply count

---

## Workflow Per Job

```
For each discovered job:

1. SCOUT AGENT: Discover Job
   -> Search platforms for matching jobs
   -> Extract job URLs and basic metadata
   -> Return: job_url, title, company, platform

2. CHECK DATABASE
   -> Query applications.db for existing application
   -> If exists: SKIP (duplicate)
   -> If not: CONTINUE

3. ANALYZER AGENT: Evaluate Fit
   -> Fetch full job description
   -> Check against disqualify_keywords
   -> Score fit (salary, location, skills match)
   -> If score < 70%: SKIP and log
   -> Return: fit_score, salary_range, requirements

4. RESUME TAILOR AGENT: Customize Resume
   -> Read templates/resume_base.md
   -> Emphasize relevant skills from JD
   -> Export to output/resumes/{company}_{date}.pdf
   -> Return: resume_path

5. COVER LETTER AGENT: Generate Cover Letter
   -> Read job description and company info
   -> Match company culture/tone
   -> Include specific achievements
   -> Export to output/cover_letters/{company}_{date}.pdf
   -> Return: cover_letter_path

6. APPLICATION AGENT: Submit Application
   -> Navigate to application page
   -> Check if account required
   -> If account needed: CALL Account Manager Agent
   -> Fill form fields
   -> Upload resume and cover letter
   -> Handle CAPTCHAs
   -> Submit application
   -> Return: status, confirmation_number

7. EMAIL AGENT: Notify and Log
   -> Insert record to applications.db
   -> Send email notification
   -> Return: email_sent, db_record_id

8. UPDATE STATE
   -> Increment daily_count
   -> Update ralph-state.json
   -> Check if daily_count >= 100
   -> If yes: OUTPUT <promise>DAILY-LIMIT-REACHED</promise>
```

---

## Application Portal Handling

### Known Portals

| Portal | Strategy |
|--------|----------|
| LinkedIn Easy Apply | Quick apply, bonus only |
| Indeed Easy Apply | Quick apply, bonus only |
| Workday | Full application, account creation |
| Greenhouse | Full application, usually no account |
| Lever | Full application, usually no account |
| iCIMS | Full application, account creation |
| ADP | Full application, account creation |
| Taleo | Full application, account creation |
| SmartRecruiters | Full application, usually no account |

### Account Creation Strategy
1. Check credentials.json for existing account
2. If not found: Create new account
   - Email: `you+{company_slug}@example.com`
   - Password: Generated 16-char with special chars
3. Store credentials immediately
4. Continue with application

---

## Rate Limiting Awareness

### Per-Platform Limits (Soft)
| Platform | Recommended Max/Hour |
|----------|---------------------|
| LinkedIn | 25 |
| Indeed | 30 |
| Dice | 20 |
| ZipRecruiter | 25 |
| Company Portals | No limit |

### Response
If rate limiting detected:
- Log to daily digest
- Rotate to different platform
- Continue with other applications
- Note affected platform in state

---

## Browser Tool Duality

**CRITICAL: Only Chrome DevTools MCP can upload documents.**

The system uses TWO browser automation toolkits:

| Tool Suite | Use Case | Can Upload Files? |
|------------|----------|-------------------|
| Claude Chrome Extension (`mcp__claude-in-chrome__*`) | Easy Apply only, Gmail | **No** |
| Chrome DevTools MCP (`mcp__chrome-devtools__*`) | All external applications, document uploads | **Yes** |

### Tool Selection Rules

| Application Type | Tool | Reason |
|------------------|------|--------|
| LinkedIn Easy Apply | Chrome Extension | No document upload needed |
| Indeed Easy Apply | Chrome Extension | No document upload needed |
| Gmail | Chrome Extension | Authentication, no files |
| Greenhouse, Lever, Workday | **Chrome DevTools** | Requires resume/cover letter upload |
| Any external portal | **Chrome DevTools** | Requires document upload |
| Job discovery | Chrome DevTools | More reliable navigation |

**Key Insight**: If the application requires uploading a tailored resume or cover letter, you MUST use Chrome DevTools MCP.

---

## Completion Promises

### Daily Limit Reached
```
<promise>DAILY-LIMIT-REACHED: 100 applications submitted today</promise>
```

### No More Jobs
```
<promise>NO-MORE-JOBS: All matching jobs processed from all platforms</promise>
```
