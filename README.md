# job-search-skills

Three coordinated [Claude Code](https://claude.ai/code) skills that turn your terminal into a job search pipeline: scan sources, verify postings are live, adapt your CV, track every application.

```
/job:find    →  /job:apply    →  /job:cv
   scan           apply             adapt
  sources         queue             CV
```

---

## Demo

```
> /job:find

Scanning sources...

| # | Role                       | Company     | Salary     | Timezone   | Why            | Source           |
|---|----------------------------|-------------|------------|------------|----------------|------------------|
| 1 | Senior AI Engineer         | Acme Corp   | $170–200k  | US/EU      | TS + agents    | tg: Remote AI/ML |
| 2 | Fullstack Product Engineer | Linear      | $160–190k  | Anywhere   | TS, Node, LLMs | hn: Who's Hiring |
| 3 | Applied AI Engineer        | Startup Inc | $150–180k  | US/LatAm   | RAG + React    | yc: Jobs         |

Add all 3? (y/n)

📊 Session signals:
  Remote AI/ML     — 3 valid / 11 scanned  ✅
  IT вакансии RU   — 0 valid / 3 checked   ⚠️ bailed (3 invalid in a row)
```

```
> /job:apply

Checking #1 — Acme Corp — Senior AI Engineer... ✓ live

💰 $170–200k  🌍 Remote, US/EU timezone  🛠 TypeScript, Node.js, LLMs
🔗 https://jobs.ashbyhq.com/acme/...
📋 Ashby form — fill out and attach PDF

Shall we apply?
> yes

[CV adapted for Acme Corp — summary rewritten, skills reordered]
[PDF generated → ~/Documents/CVs/2026-04-28_01_YourName.pdf]

Did you apply?
> yes

✓ Marked applied. Source stats updated. Next?
```

---

## Install

```bash
git clone https://github.com/socaseinpoint/job-search-skills.git
cd job-search-skills
bash install.sh
```

That's it. Skills are copied to `~/.claude/skills/` and a blank `job_search.md` is created at `~/.claude/job_search.md`.

---

## Configure

Three things to fill in:

**1. Your profile** — `~/.claude/skills/job-cv/SKILL.md`, section `## Who You Are`

```
Your Name — Senior [Role], [N]+ years, based in [City] (UTC[offset]).
Core stack: TypeScript, Node.js, ...
Current role: Company (date–present) — one-line product description.
```

**2. Your job sources** — `~/.claude/skills/job-find/SKILL.md`, section `## Sources`

```markdown
| Source ID         | Name              | Language | Type             |
|-------------------|-------------------|----------|------------------|
| YOUR_CHANNEL_ID_1 | Remote AI/ML Jobs | EN       | Telegram channel |
| YOUR_CHANNEL_ID_2 | Some RU channel   | RU       | Telegram channel |
```

For Telegram channels: use the numeric channel ID (find it with [@userinfobot](https://t.me/userinfobot) or similar).
Web sources (HN, YC, Wellfound) work out of the box — Claude searches them directly.

**3. Your CV HTML** — place your CV as `~/.claude/skills/job-cv/history/YYYY-MM-DD_base.html`

If you don't have an HTML CV yet, ask Claude: `write me a clean single-page HTML CV from this profile` and paste your profile.

---

## How it works

### `/job:find`

Scans your sources in priority order (ranked by `Applied/Added` ratio from past sessions). For each candidate role checks: stack match, remote policy, timezone, company type (not outsourcing), salary tier. Presents a table, asks which to add. Updates `job_search.md` and source stats.

**Bail-early logic:** if a source produces 3 invalid results in a row with 0 valid matches, it skips to the next source instead of wasting time. Reports this in the session summary.

**Low-yield detection:** after the session, sources with `Added ≥ 10` and `Applied = 0` are flagged. If fewer than 3 valid matches are found total, Claude asks whether to expand the search — never relaxes filters on its own.

### `/job:apply`

Works through the queue one role at a time:

1. **Verify the posting is live** — fetches the URL, confirms it's a real posting (not "Job not found" / 404). If closed, marks it and moves to the next.
2. **Extract the JD** — requirements, stack, salary, timezone, any geo blockers.
3. **Present to you** — role summary + apply link + how to apply. Waits for "yes".
4. **Adapt the CV** — calls `/job:cv` with the company name and JD signals.
5. **Wait for confirmation** — only marks `applied` after you confirm you submitted. Never marks it prematurely.
6. **Update source stats** — increments `Applied` count for the role's source.

### `/job:cv`

Adapts the CV HTML for a specific role:
- Rewrites the summary to match the company's tone and keywords
- Reorders the skills section to surface the most relevant technologies first
- Reorders bullet emphasis within jobs — never invents metrics or facts

Generates a PDF via Chrome headless (served from a local Python HTTP server — required because Chrome sandbox blocks `file://` URLs). Opens in Preview.

History is archived: `~/.claude/skills/job-cv/history/YYYY-MM-DD_company.html`.

---

## Tracking file

`~/.claude/job_search.md` is the single source of truth:

```markdown
## Queue
- [ ] 1. Acme Corp — Senior AI Engineer
- [x] 2. Some Co — Fullstack Lead

## Status
| # | Role | Company | Status | Source | Notes |
...

## Sources — Effectiveness Tracker
| Source | Added | Applied | Response | Interview | Offer |
| tg: Remote AI/ML | 12 | 4 | 1 | 0 | 0 |
```

Over time you learn which sources actually convert to interviews.

---

## Requirements

- [Claude Code](https://claude.ai/code) (CLI)
- macOS (PDF generation uses Chrome + open)
- Google Chrome (for headless PDF)
- Python 3 (for the local HTTP server — usually pre-installed)

Linux/Windows: replace the Chrome path and `open -a Preview` in `job:cv/SKILL.md`.

---

## License

MIT
