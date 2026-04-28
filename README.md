# Job Search Skills for Claude Code

A toolkit of three coordinated Claude Code skills that automate the job search workflow for senior engineers: find vacancies, verify them, adapt your CV, and track applications — all from the terminal.

## Skills

| Command | Purpose |
|---------|---------|
| `/job:find` | Scan job sources (Telegram channels, HN, YC, Wellfound). Filter by your profile. Tag by source. Update tracking file. |
| `/job:apply` | Pick next pending role → verify posting is live → show link → wait for "go" → adapt CV → wait for confirmation → mark applied + update source stats |
| `/job:cv` | Adapt your CV HTML for a specific role, generate PDF via Chrome headless, open in Preview |

## Typical flow

```
/job:find          → finds new vacancies, adds to queue with source tags
/job:apply         → works through queue one by one (auto-calls /job:cv)
/job:cv Company    → standalone CV adaptation for a specific role
```

## What's tracked

`job_search.md` is the single source of truth:
- **Queue** — ordered list, `[ ]` pending / `[x]` done
- **Status table** — role, company, status, source, notes
- **Sources Effectiveness Tracker** — per-channel stats: Added → Applied → Response → Interview → Offer

Over time you learn which sources actually convert to interviews. Low-yield sources get flagged automatically.

## Setup

1. Copy `skills/` into `~/.claude/skills/`
2. Edit each `SKILL.md` to fill in your profile:
   - `job:cv` → fill in "Who You Are" section with your stack and work history
   - `job:find` → add your Telegram channel IDs (or other sources)
   - `job:apply` → paths are already generic (`~/.claude/`)
3. Create `~/.claude/job_search.md` using the template in `job_search_template.md`
4. Install Chrome (for PDF generation) and Python 3 (for the local server)

## PDF generation

CV is stored as HTML in `~/.claude/skills/job-cv/history/`. PDF is generated via Chrome headless fetching from a local Python server (avoids Chrome sandbox blocking `file://` URLs).

```bash
pkill -f "http.server" 2>/dev/null; sleep 1
cd /tmp && python3 -m http.server 9292 &
sleep 1
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new --disable-gpu --no-margins --no-pdf-header-footer \
  --print-to-pdf="/tmp/cv_out.pdf" "http://localhost:9292/cv.html"
kill %1 2>/dev/null
```

A valid PDF is ~150KB+. If it's ~23KB it's a Chrome error page — check that the server is running.

## Source reflection

`/job:find` bails early from dead sources (3 invalid results in a row = skip to next source). After each session it shows a signal quality report. When sources run dry it asks you whether to expand the search (new sources, relaxed filters) — never decides on its own.

## Skills are Claude Code skills

Each `SKILL.md` has a frontmatter with `name: job:find` etc. Claude Code loads them automatically from `~/.claude/skills/`. Invoke with `/job:find`, `/job:apply`, `/job:cv`.
