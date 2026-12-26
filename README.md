# School Attendance

A fast, offline-first Android app for taking morning roll call in small schools.

Built with Flutter. Supports **English**, **Arabic (RTL)**, and **Korean** — in both the app UI and the PDF reports.

> All data stays on your phone. No accounts, no cloud, no tracking, no ads.

---

## Features

### Morning Meeting screen
- Date selector (calendar, previous day, next day)
- Live daily counts: **Present · Absent · Excused · Unmarked**
- One-tap **P / A / E** buttons per student
- Tap the same button again to unmark
- Search bar to find a student by name
- Collapsible group lists
- Collapsible **"Who to watch today"** card (Gift / Backup / At Risk / Insufficient)
- **Finish Roll Call** button with daily summary
- Tap a student's name or photo → full attendance history with dates

### Students & Groups
- Add / Edit / Delete students (with confirmation)
- Optional **photo** per student
- **Three names** per student: English / Arabic / Korean
- **Parent phone** field (for WhatsApp / SMS reports)
- **Expel** (keeps history, hidden from morning list) and **Restore**
- Groups: add, rename, delete (students moved safely to another group)
- Cannot delete the last remaining group

### Gift & Expulsion rules
- **Monthly gift rules** based on days off (Absent + Excused):
  - **0–1 days off** → 🟢 Gift Eligible
  - **2 days off** → 🟡 Backup
  - **3+ days off** → 🔴 No Gift
  - **Fewer than 3 marked school days** → ⚪ Insufficient data
- **Expulsion warning** after N consecutive unexcused absences (configurable, default 4)
- Only **school days** count (per Settings → School Days)

### PDF reports (4)
1. **Student Names Only** — roster (with group filter)
2. **Attendance Report** — any start/end date, per-student totals + every recorded date
3. **Daily Absentee Report** — one day, counts + list of absent and excused students
4. **Monthly Gift Report** — per-student days off + gift status + summary lists

All reports include school name, manager name, and logo (if set), with embedded Arabic / Korean / English fonts — **works fully offline**.

### WhatsApp / SMS reports
- Tap **⋮ → Send Report (WhatsApp)** on any student
- Choose **Today / This Week / This Month**
- Message lists each date with status (e.g., *Present: Dec 20, 21, 23 · Absent: Dec 22 · Excused: Dec 24*)
- Opens WhatsApp or SMS with the message pre-filled

### Alarms & notifications
- **Daily alarms** — repeat on your chosen school days
- **Special Events** — one-time alarms for a specific date
- Each alarm: name, time, sound (**Alarm** / **Notification**), enable/disable
- **Test Alarm** (5-second test)
- Follows Settings → School Days

### Settings & Branding
- School name, Manager name
- **School logo** (shown in app header and all PDFs)
- **5 background color presets**
- **School Days selector** (Mon–Sun)
- Expulsion warning threshold
- Language: **English / العربية / 한국어**

### Security & Backup
- Optional **PIN lock** (4–6 digits) — set, change, remove
- **Backup & Restore** to a `.json` file (contains groups, students, attendance, settings)
- **Clear All Data** for starting fresh (with confirmation)

---

## Supported languages

| Language | App UI | PDF reports |
|---|---|---|
| English | ✅ | ✅ |
| العربية (RTL) | ✅ | ✅ |
| 한국어 | ✅ | ✅ |

Student names can be entered in all three languages.

---

## Technical details

- **Flutter** (Dart)
- Local storage: `shared_preferences` (JSON)
- PDF: `pdf` + `printing` (with embedded Arabic/Korean fonts)
- Notifications: `flutter_local_notifications` + `timezone` + `flutter_timezone`
- Photos: `image_picker`
- Files: `file_picker`
- Sharing: `url_launcher` (WhatsApp / SMS)
- **Android 7.0+** (API 24)
- Signed release APK (permanent signing key)

---

## How to run (developer)

```bash
flutter pub get
flutter run
See [PRIVACY.md](PRIVACY.md) for the full Privacy & Data Policy (English & Arabic).
