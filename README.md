# Schedule HUD for Rainmeter (EduPage Sync)

Minimalist glassmorphic desktop timetable widget for **Rainmeter** with automatic **EduPage** synchronization, instant themes, live lesson countdowns, and quick homework notes.

## Features

- **Live Hero Header** — Shows your current or upcoming lesson, classroom, countdown timer, and real-time progress bar.
- **3 Instant Themes** — Switch smoothly between **GLASS**, **FROST**, and **SMOKE** without refreshing or losing your selected day.
- **EduPage Auto-Sync** — Fetches your weekly timetable automatically via `edupage-api` (supports background hourly sync via Windows Task Scheduler).
- **Homework Notes** — Right-click any lesson card to attach or edit a note (`HW: ...`), saved locally.
- **Custom Subject & Club Renaming** — Rename generic EduPage entries (e.g. clubs or electives) into clean display names via `@Resources/overrides.json`.
- **Full Unicode Support** — Cleanly renders Latin, Cyrillic, and accented characters.
- **Demo Mode Out of the Box** — Works immediately with a sample timetable before you connect EduPage.

---

## Requirements

- **Windows 10 / 11**
- **[Rainmeter 4.5+](https://www.rainmeter.net/)**
- **Python 3.9+** (only needed for EduPage sync; make sure *"Add Python to PATH"* is checked)

---

## Quick Install (for Testers & Users)

1. Download this repository as a ZIP (or clone it):
   ```powershell
   git clone https://github.com/<YOUR_USERNAME>/<YOUR_REPO>.git "$env:USERPROFILE\Documents\Rainmeter\Skins\Schedule"
   ```
   *(If downloading a ZIP, extract it so `Schedule.ini` is inside `Documents\Rainmeter\Skins\Schedule\Schedule.ini`.)*
2. Open **Rainmeter** -> click **Refresh all** -> load **`Schedule\Schedule.ini`**.
   - A built-in demo schedule will load immediately so you can test the UI and themes right away.

---

## Connecting EduPage

### Option 1: One-click setup script (Recommended)
1. Double-click `@Resources\setup_sync.bat`.
2. It installs `edupage-api`, optionally prompts for your EduPage login, registers an hourly background sync task in Windows Task Scheduler, and runs the first sync.

### Option 2: In-widget setup
1. Install the Python library once:
   ```powershell
   python -m pip install -r requirements.txt
   ```
2. Click the **`EDUPAGE`** pill on the widget (or **right-click** it anytime to change credentials).
3. Enter:
   - Your school subdomain (e.g., `myschool` from `https://myschool.edupage.org`)
   - Your EduPage username
   - Your EduPage password *(masked input, saved locally only)*

---

## Controls

| Action | Behavior |
|---|---|
| Click `MON` – `SAT` | Preview any weekday's schedule |
| Click `‹ TODAY` | Jump back to today's schedule |
| Click `GLASS` / `FROST` / `SMOKE` | Cycle visual theme instantly |
| **Left-click** `EDUPAGE` | Sync timetable now (or open setup if not configured) |
| **Right-click** `EDUPAGE` | Open EduPage login wizard |
| **Right-click** any lesson card | Add, edit, or clear a homework note (leave empty to delete) |

### EduPage Status Dot
- **Green** — Configured & last sync succeeded
- **Amber** — Syncing in progress
- **Red** — Last sync failed (check `@Resources/sync.log`)
- **Muted white** — Demo mode / not configured yet

---

## Customizing Subject Names & Clubs (`overrides.json`)

If EduPage gives a club or lesson a generic or overly long name, copy `@Resources/overrides.example.json` to `@Resources/overrides.json` and customize it:

```json
{
  "rename_subjects": {
    "GENERIC CLUB NAME": {
      "name": "OLYMPIAD GEOGRAPHY",
      "group": "CLUB"
    }
  },
  "rules": [
    {
      "match": {
        "days": [2, 4],
        "start": "18:30"
      },
      "set": {
        "name": "OLYMPIAD GEOGRAPHY",
        "group": "CLUB"
      }
    }
  ]
}
```

You can also customize fonts or the free-time header label (`ClassLabel`) in `@Resources/Variables.inc`.

---

## Privacy & Security

All personal files are strictly ignored by `.gitignore` and **never leave your PC**:
- `@Resources/credentials.json` (your EduPage login & password)
- `@Resources/schedule_data.lua` (your synced timetable & teachers)
- `@Resources/notes_data.lua` (your homework notes)
- `@Resources/overrides.json` (your personal subject rules)
- `@Resources/sync.log` & `@Resources/sync_status.lua`

> **Note for contributors:** Never run `git add -f` on `credentials.json`.

---

## License

MIT — see [LICENSE](LICENSE).
