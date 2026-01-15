-- Job Hunter Database Schema
-- SQLite database for tracking applications, accounts, and logs

-- Applications table: Core tracking of all job applications
CREATE TABLE IF NOT EXISTS applications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    job_url TEXT UNIQUE NOT NULL,
    company TEXT NOT NULL,
    position TEXT NOT NULL,
    location TEXT,
    location_type TEXT CHECK(location_type IN ('remote', 'hybrid', 'onsite')),
    salary_min INTEGER,
    salary_max INTEGER,
    salary_currency TEXT DEFAULT 'USD',
    platform TEXT CHECK(platform IN ('linkedin', 'indeed', 'dice', 'ziprecruiter', 'company_portal')),
    portal_type TEXT,
    fit_score INTEGER CHECK(fit_score >= 0 AND fit_score <= 100),
    status TEXT CHECK(status IN ('discovered', 'analyzing', 'skipped', 'applying', 'submitted', 'failed', 'interview', 'rejected', 'offer')) DEFAULT 'discovered',
    skip_reason TEXT,
    application_type TEXT CHECK(application_type IN ('easy_apply', 'full_application')),
    resume_version TEXT,
    cover_letter_path TEXT,
    confirmation_number TEXT,
    email_used TEXT,
    account_id INTEGER REFERENCES accounts(id),
    posted_date DATE,
    applied_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for common queries
CREATE INDEX IF NOT EXISTS idx_applications_status ON applications(status);
CREATE INDEX IF NOT EXISTS idx_applications_company ON applications(company);
CREATE INDEX IF NOT EXISTS idx_applications_platform ON applications(platform);
CREATE INDEX IF NOT EXISTS idx_applications_created ON applications(created_at);
CREATE INDEX IF NOT EXISTS idx_applications_job_url ON applications(job_url);

-- Accounts table: Track created portal accounts
CREATE TABLE IF NOT EXISTS accounts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    company TEXT NOT NULL,
    company_slug TEXT NOT NULL,
    portal_type TEXT,
    portal_url TEXT NOT NULL,
    email TEXT NOT NULL,
    password_hash TEXT,
    security_questions TEXT,
    verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_used TIMESTAMP,
    UNIQUE(portal_url, email)
);

CREATE INDEX IF NOT EXISTS idx_accounts_company ON accounts(company);
CREATE INDEX IF NOT EXISTS idx_accounts_portal ON accounts(portal_url);

-- Jobs applied per account
CREATE TABLE IF NOT EXISTS account_jobs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    account_id INTEGER REFERENCES accounts(id),
    application_id INTEGER REFERENCES applications(id),
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Email log
CREATE TABLE IF NOT EXISTS email_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email_type TEXT CHECK(email_type IN ('per_application', 'daily_digest', 'error', 'verification')),
    recipient TEXT NOT NULL,
    subject TEXT NOT NULL,
    body_preview TEXT,
    application_id INTEGER REFERENCES applications(id),
    status TEXT CHECK(status IN ('sent', 'failed', 'bounced')),
    error_message TEXT,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_email_log_type ON email_log(email_type);
CREATE INDEX IF NOT EXISTS idx_email_log_sent ON email_log(sent_at);

-- Job requirements
CREATE TABLE IF NOT EXISTS job_requirements (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    application_id INTEGER REFERENCES applications(id),
    requirement_type TEXT CHECK(requirement_type IN ('required_skill', 'preferred_skill', 'education', 'experience', 'other')),
    requirement_text TEXT NOT NULL,
    matched BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_requirements_app ON job_requirements(application_id);

-- Daily stats
CREATE TABLE IF NOT EXISTS daily_stats (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date DATE UNIQUE NOT NULL,
    jobs_discovered INTEGER DEFAULT 0,
    jobs_applied INTEGER DEFAULT 0,
    jobs_skipped INTEGER DEFAULT 0,
    jobs_failed INTEGER DEFAULT 0,
    linkedin_count INTEGER DEFAULT 0,
    indeed_count INTEGER DEFAULT 0,
    dice_count INTEGER DEFAULT 0,
    ziprecruiter_count INTEGER DEFAULT 0,
    company_portal_count INTEGER DEFAULT 0,
    accounts_created INTEGER DEFAULT 0,
    captchas_solved INTEGER DEFAULT 0,
    rate_limits_hit INTEGER DEFAULT 0,
    avg_fit_score REAL,
    runtime_minutes INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_daily_stats_date ON daily_stats(date);

-- Error log
CREATE TABLE IF NOT EXISTS error_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    error_type TEXT,
    error_message TEXT,
    stack_trace TEXT,
    application_id INTEGER REFERENCES applications(id),
    agent TEXT,
    recoverable BOOLEAN,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_error_log_type ON error_log(error_type);
CREATE INDEX IF NOT EXISTS idx_error_log_created ON error_log(created_at);

-- Triggers
CREATE TRIGGER IF NOT EXISTS update_applications_timestamp
AFTER UPDATE ON applications
BEGIN
    UPDATE applications SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

-- Views
CREATE VIEW IF NOT EXISTS v_today_applications AS
SELECT * FROM applications
WHERE date(created_at) = date('now')
ORDER BY created_at DESC;

CREATE VIEW IF NOT EXISTS v_status_summary AS
SELECT status, COUNT(*) as count, AVG(fit_score) as avg_fit_score
FROM applications GROUP BY status;

CREATE VIEW IF NOT EXISTS v_platform_stats AS
SELECT platform, COUNT(*) as total,
    SUM(CASE WHEN status = 'submitted' THEN 1 ELSE 0 END) as submitted,
    SUM(CASE WHEN status = 'skipped' THEN 1 ELSE 0 END) as skipped,
    SUM(CASE WHEN status = 'failed' THEN 1 ELSE 0 END) as failed,
    AVG(fit_score) as avg_fit_score
FROM applications GROUP BY platform;

CREATE VIEW IF NOT EXISTS v_recent_activity AS
SELECT date(created_at) as date, COUNT(*) as total_applications,
    SUM(CASE WHEN status = 'submitted' THEN 1 ELSE 0 END) as submitted,
    SUM(CASE WHEN status = 'skipped' THEN 1 ELSE 0 END) as skipped
FROM applications
WHERE created_at >= datetime('now', '-7 days')
GROUP BY date(created_at) ORDER BY date DESC;
