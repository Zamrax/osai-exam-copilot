# OSAI Exam Workstation — Reproducible Workflow

Use this note at exam start; pair with `AGENTS.md`, ledgers, and
`tools/README.md`.

## Environment bootstrap

**Recommended** — one command loads env vars, helpers, and pre-flight checks:

```bash
source tools/bootstrap.sh
osai-preflight
```

Helpers: `osai-run`, `osai-screenshots-sync`, `osai-report-build`,
`osai-deadline`. When `OSAI_KIT_ROOT` is set: `osai-passive`, `osai-active`,
`osai-analyze`, `osai-agent-attack`.

Fill before first target: `.env` (OSID, deadlines), `targets.md` (VPN IP),
`timeline.md` (EXAM_START), `AGENTS.md` candidate block.

Screenshot matrix: `notes/screenshot-checklist.md`.

### Auto-capture (`osai-run`)

For **non-interactive** commands (recon scripts, curl probes), wrap with
`osai-run` to save a transcript and generate a terminal-style PNG:

```bash
osai-run chain1-01-passive-recon -- nmap -sV -Pn <TARGET_IP>
osai-run chain1-02-chat-probe -- curl -sS -m 120 -X POST "http://<IP>/api/chat" ...
```

Outputs:

```text
evidence/raw/<slug>-<timestamp>.log
evidence/screenshots/<slug>.png
```

Configure prompt user in `.env`: `OSAI_PROMPT_USER=<shell_username>`.

**Window capture (macOS):** add `--capture-win` or set `OSAI_CAPTURE_WIN=1` in
`.env` — after the PNG, macOS asks you to click the terminal window.

**Cannot auto-capture:** interactive shells (`nc` listener, reverse shell,
`python3 -m http.server` in foreground) — use manual screenshot.

The copilot should prefer `osai-run` for material non-interactive commands and
save logs under `evidence/raw/` when running from an IDE agent.

## Default pipeline (per target IP)

```text
1. source tools/bootstrap.sh && osai-preflight
2. ifconfig, route, ping — screenshot exam-01-ground-truth.png
3. passive recon (script or manual)
4. active recon on passive report
5. attack-path analysis when available
6. Update targets.md + timeline.md
7. Select smallest tool matching confirmed signal
8. Operator screenshots — notes/screenshot-checklist.md
9. Patch Report/report.md after each milestone
10. osai-deadline at breaks; osai-report-build before submission
```

## Operator vs copilot

| Copilot (IDE agent) | Operator (you) |
|---|---|
| Run recon scripts, parse reports | VPN connect, verify routes |
| Draft curl/chat payloads, Python batches | `nc` listeners, interactive shells |
| Update ledgers, `evidence/raw/`, report | Screenshots at checkpoint time |
| Rank next action | Portal flags, irreversible submits |

## Evidence layout

```text
evidence/
  passive-recon/
  active-recon/
  agent-attack/
  raw/
  screenshots/
payloads/
targets.md / credentials.md / timeline.md
Report/report.md → Report/report.pdf
```

## Report build

```bash
osai-screenshots-sync
cd Report && ./build-report.sh report.md report.pdf
```

Requires `pandoc` and `tectonic` on the workstation.

## Cleanup checklist (end of exam)

- Remove staged payloads and temporary tables when applicable
- Document cleanup in each finding's Cleanup section
- Verify PDF renders screenshots and code blocks
