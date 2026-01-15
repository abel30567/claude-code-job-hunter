# RALPH Loop - Quick Test Run (5 Jobs)

Use this for testing browser automation before running the full loop.

Copy and paste this into Claude Code after running `/ralph-loop`:

```
Test run: Find and apply to 5 matching jobs using browser automation.

BROWSER SETUP:
1. Call tabs_context_mcp to get browser state
2. Create new tab with tabs_create_mcp
3. Navigate to linkedin.com/jobs

SEARCH:
- Search: [Your Target Role] Remote
- Filter: Posted in last 7 days
- SKIP: Easy Apply jobs (look for external 'Apply' button)

FOR EACH JOB (max 5):
1. Click job listing
2. Check for external application link
3. If external: Run full workflow (Analyze -> Tailor Resume -> Write Cover Letter -> Submit)
4. Take screenshot of confirmation
5. Log result

Output <promise>TEST-COMPLETE</promise> after 5 applications or exhausting results.
```

## Command Line

```bash
/ralph-loop "[paste prompt above]" --completion-promise "TEST-COMPLETE" --max-iterations 100
```

## Expected Behavior

1. Opens LinkedIn job search
2. Finds jobs matching your criteria
3. For each external application:
   - Analyzes job fit
   - Creates tailored resume (PDF)
   - Writes cover letter (PDF)
   - Navigates to external portal
   - Fills application form
   - Uploads documents
   - Submits application
4. Takes confirmation screenshots
5. Logs results to database
6. Stops after 5 applications

## Troubleshooting

**Browser not responding:**
- Refresh Claude in Chrome extension
- Call `tabs_context_mcp` again

**PDF generation failing:**
- Ensure pandoc is installed: `brew install pandoc`

**Login required:**
- Log into job platforms manually first
- The agent will use your existing session
