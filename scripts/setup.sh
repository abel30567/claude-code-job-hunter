#!/bin/bash
# Job Hunter Agent - Setup Script
# Initializes database, directories, and configuration

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}   Job Hunter Agent - Setup${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""
echo "Project root: $PROJECT_ROOT"
echo ""

# 1. Create directories if they don't exist
echo -e "${YELLOW}[1/7] Creating directories...${NC}"
mkdir -p "$PROJECT_ROOT/config"
mkdir -p "$PROJECT_ROOT/data"
mkdir -p "$PROJECT_ROOT/output/resumes"
mkdir -p "$PROJECT_ROOT/output/cover_letters"
mkdir -p "$PROJECT_ROOT/logs"
mkdir -p "$PROJECT_ROOT/state"
mkdir -p "$PROJECT_ROOT/templates"
mkdir -p "$PROJECT_ROOT/schemas"
mkdir -p "$PROJECT_ROOT/docs"
mkdir -p "$PROJECT_ROOT/prompts"
echo -e "${GREEN}   Directories created.${NC}"

# 2. Initialize SQLite database
echo -e "${YELLOW}[2/7] Initializing database...${NC}"
DB_PATH="$PROJECT_ROOT/data/applications.db"
SCHEMA_PATH="$PROJECT_ROOT/schemas/database.sql"

if [ -f "$DB_PATH" ]; then
    echo -e "${YELLOW}   Database already exists at $DB_PATH${NC}"
    read -p "   Do you want to reset it? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm "$DB_PATH"
        sqlite3 "$DB_PATH" < "$SCHEMA_PATH"
        echo -e "${GREEN}   Database reset and initialized.${NC}"
    else
        echo -e "${YELLOW}   Keeping existing database.${NC}"
    fi
else
    if [ -f "$SCHEMA_PATH" ]; then
        sqlite3 "$DB_PATH" < "$SCHEMA_PATH"
        echo -e "${GREEN}   Database initialized at $DB_PATH${NC}"
    else
        echo -e "${RED}   Warning: database.sql not found. Database not initialized.${NC}"
    fi
fi

# 3. Create credentials.json from template if it doesn't exist
echo -e "${YELLOW}[3/7] Checking credentials...${NC}"
CREDS_PATH="$PROJECT_ROOT/config/credentials.json"
CREDS_TEMPLATE="$PROJECT_ROOT/config/credentials.template.json"

if [ ! -f "$CREDS_PATH" ]; then
    if [ -f "$CREDS_TEMPLATE" ]; then
        cp "$CREDS_TEMPLATE" "$CREDS_PATH"
        echo -e "${GREEN}   Created credentials.json from template.${NC}"
        echo -e "${YELLOW}   IMPORTANT: Edit $CREDS_PATH with your actual credentials.${NC}"
    else
        echo -e "${RED}   Warning: credentials.template.json not found.${NC}"
    fi
else
    echo -e "${GREEN}   credentials.json already exists.${NC}"
fi

# 4. Initialize state file
echo -e "${YELLOW}[4/7] Initializing state file...${NC}"
STATE_PATH="$PROJECT_ROOT/state/ralph-state.json"

if [ ! -f "$STATE_PATH" ]; then
    cat > "$STATE_PATH" << 'EOF'
{
  "version": "1.0.0",
  "iteration": 0,
  "daily_count": 0,
  "daily_limit": 100,
  "status": "idle",
  "current_job": null,
  "job_queue": [],
  "completed_today": [],
  "skipped_today": [],
  "failed_today": [],
  "errors": [],
  "rate_limits": {
    "linkedin": { "limited": false, "retry_after": null },
    "indeed": { "limited": false, "retry_after": null },
    "dice": { "limited": false, "retry_after": null },
    "ziprecruiter": { "limited": false, "retry_after": null }
  },
  "stats": {
    "total_applications": 0,
    "total_discovered": 0,
    "total_skipped": 0,
    "total_failed": 0,
    "accounts_created": 0,
    "captchas_solved": 0
  },
  "session": {
    "started_at": null,
    "last_activity": null,
    "run_date": null
  }
}
EOF
    echo -e "${GREEN}   State file initialized.${NC}"
else
    echo -e "${GREEN}   State file already exists.${NC}"
fi

# 5. Create .gitignore if it doesn't exist
echo -e "${YELLOW}[5/7] Checking .gitignore...${NC}"
GITIGNORE_PATH="$PROJECT_ROOT/.gitignore"

if [ ! -f "$GITIGNORE_PATH" ]; then
    cat > "$GITIGNORE_PATH" << 'EOF'
# Credentials - NEVER commit
config/credentials.json

# Database
data/*.db
data/*.db-journal

# Generated files
output/resumes/*
output/cover_letters/*
!output/resumes/.gitkeep
!output/cover_letters/.gitkeep

# Logs
logs/*.log

# State (optional - may want to track)
# state/ralph-state.json

# Python
__pycache__/
*.py[cod]
*$py.class
.Python
*.egg-info/
.eggs/
venv/
.venv/

# Node
node_modules/

# IDE
.vscode/
.idea/
*.swp
*.swo

# macOS
.DS_Store

# Screenshots and temporary files
*.png
*.tmp
EOF
    echo -e "${GREEN}   .gitignore created.${NC}"
else
    echo -e "${GREEN}   .gitignore already exists.${NC}"
fi

# 6. Create .gitkeep files for empty directories
echo -e "${YELLOW}[6/7] Creating placeholder files...${NC}"
touch "$PROJECT_ROOT/output/resumes/.gitkeep"
touch "$PROJECT_ROOT/output/cover_letters/.gitkeep"
touch "$PROJECT_ROOT/logs/.gitkeep"
touch "$PROJECT_ROOT/data/.gitkeep"
echo -e "${GREEN}   Placeholder files created.${NC}"

# 7. Check for required tools
echo -e "${YELLOW}[7/7] Checking required tools...${NC}"
MISSING_TOOLS=""

if ! command -v sqlite3 &> /dev/null; then
    MISSING_TOOLS="$MISSING_TOOLS sqlite3"
fi

if ! command -v pandoc &> /dev/null; then
    MISSING_TOOLS="$MISSING_TOOLS pandoc"
fi

if [ -n "$MISSING_TOOLS" ]; then
    echo -e "${YELLOW}   Missing tools:$MISSING_TOOLS${NC}"
    echo ""
    echo "   Install them with:"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "   brew install$MISSING_TOOLS"
    else
        echo "   sudo apt install$MISSING_TOOLS"
    fi
else
    echo -e "${GREEN}   All required tools are installed.${NC}"
fi

# Summary
echo ""
echo -e "${BLUE}======================================${NC}"
echo -e "${GREEN}   Setup complete!${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""
echo "Next steps:"
echo ""
echo -e "${YELLOW}1. Configure your profile:${NC}"
echo "   - Edit CLAUDE.md with your user profile and target criteria"
echo "   - Edit templates/resume_base.md with your resume"
echo "   - Edit templates/cover_letter_base.md with your talking points"
echo "   - Edit templates/questionnaire_answers.yaml with your info"
echo ""
echo -e "${YELLOW}2. Add credentials:${NC}"
echo "   - Edit config/credentials.json with your platform passwords"
echo "   - LinkedIn, Indeed, Dice accounts needed"
echo ""
echo -e "${YELLOW}3. Install Chrome extension:${NC}"
echo "   - Install 'Claude in Chrome' from Chrome Web Store"
echo "   - Sign in with your Anthropic account"
echo ""
echo -e "${YELLOW}4. Start the agent:${NC}"
echo "   cd $PROJECT_ROOT"
echo "   claude"
echo "   # Then run: /ralph-loop (paste from prompts/ralph-loop.md)"
echo ""
