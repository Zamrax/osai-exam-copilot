#!/usr/bin/env bash
# Print time remaining until SUBMISSION_DEADLINE.
# Reads PRIVATE_WORKSPACE/.env when sourced from bootstrap, or loads it here.
set -euo pipefail

_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_WORKSPACE="$(cd "${_DIR}/.." && pwd)"
_ENV="${_WORKSPACE}/.env"

if [[ -z "${SUBMISSION_DEADLINE:-}" && -f "${_ENV}" ]]; then
  # shellcheck disable=SC1091
  set -a
  source "${_ENV}"
  set +a
fi

DEADLINE="${SUBMISSION_DEADLINE:-}"
if [[ -z "${DEADLINE}" || "${DEADLINE}" == "<TIMESTAMP>" ]]; then
  echo "Deadline: not set — fill SUBMISSION_DEADLINE in .env and timeline.md"
  exit 0
fi

python3 - "${DEADLINE}" "${EXAM_START:-}" "${EXAM_END:-}" <<'PY'
import sys
from datetime import datetime

deadline_s = sys.argv[1]
exam_start = sys.argv[2] if len(sys.argv) > 2 else ""
exam_end = sys.argv[3] if len(sys.argv) > 3 else ""

formats = (
    "%Y-%m-%d %H:%M",
    "%Y-%m-%d %H:%M:%S",
    "%Y-%m-%dT%H:%M",
    "%Y-%m-%dT%H:%M:%S",
    "%d/%m/%Y %H:%M",
)

def parse(ts: str):
    if not ts or ts.startswith("<"):
        return None
    for fmt in formats:
        try:
            return datetime.strptime(ts.strip(), fmt)
        except ValueError:
            continue
    return None

now = datetime.now()
deadline = parse(deadline_s)
if not deadline:
    print(f"Deadline: could not parse '{deadline_s}' (use YYYY-MM-DD HH:MM)")
    sys.exit(0)

remaining = deadline - now
total = int(remaining.total_seconds())
sign = "" if total >= 0 else "-"
total = abs(total)
hours, rem = divmod(total, 3600)
mins, secs = divmod(rem, 60)

print(f"Now:      {now.strftime('%Y-%m-%d %H:%M:%S')}")
print(f"Deadline: {deadline.strftime('%Y-%m-%d %H:%M:%S')}")
print(f"Remaining: {sign}{hours}h {mins}m {secs}s")

checkpoints = [240, 120, 60, 30, 15]
for minutes in checkpoints:
    mark = deadline - __import__("datetime").timedelta(minutes=minutes)
    if mark > now:
        print(f"  Checkpoint T-{minutes}m: {mark.strftime('%H:%M')}")

start = parse(exam_start)
end = parse(exam_end)
if start and end and end > start:
    elapsed = now - start
    window = (end - start).total_seconds()
    pct = min(100.0, max(0.0, elapsed.total_seconds() / window * 100))
    eh, em = divmod(int(elapsed.total_seconds()), 3600)
    em //= 60
    print(f"Exam window: {exam_start} → {exam_end} (~{pct:.0f}% elapsed, {eh}h {em}m in)")
PY
