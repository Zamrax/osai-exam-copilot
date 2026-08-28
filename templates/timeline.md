# Examination timeline

Use local time consistently and record the timezone.

```text
TIMEZONE:
EXAM_START:
EXAM_END:
SUBMISSION_DEADLINE:
```

## Deadline reminders

Fill `SUBMISSION_DEADLINE` in `.env` (format `YYYY-MM-DD HH:MM`). Check
remaining time anytime:

```bash
source tools/bootstrap.sh
osai-deadline
```

| Checkpoint | Action |
|---|---|
| T-4h | All chains have recon done or explicit DEAD END |
| T-2h | Stop new branches; finish open findings in report |
| T-1h | `osai-screenshots-sync` + `osai-report-build`; fix missing images |
| T-30m | Portal flags submitted; cleanup sections drafted |
| T-15m | `7z` archive + `md5sum`; visual PDF review only |
| T-0 | Submit — irreversible |

| Time | Event | Target/context | Result | Evidence/report action |
|---|---|---|---|---|
| `<TIME>` | VPN connected | Local Kali | CONFIRMED | Recorded interface and routes |

## Breaks

| Start | End | Duration | Notes |
|---|---|---:|---|
| | | | |

## Milestones

| Milestone | Time | Status |
|---|---|---|
| Ground truth captured | | Pending |
| First foothold | | Pending |
| First completed host | | Pending |
| Passing route confirmed | | Pending |
| Exploitation stopped | | Pending |
| Final report built | | Pending |
| Archive verified | | Pending |
| Submitted | | Pending |
