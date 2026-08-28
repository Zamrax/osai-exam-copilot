# OSAI exam workstation tools

Helper scripts copied into the private exam workspace. They automate evidence
capture, deadline tracking, and report packaging. They do not contain exam
solutions or target data.

## Quick start

```bash
export OSAI_PRIVATE_WORKSPACE="$HOME/osai-private-exam"
source "$OSAI_PRIVATE_WORKSPACE/tools/bootstrap.sh"
osai-preflight
```

Fill `.env` first (`OSID`, `EXAM_START`, `SUBMISSION_DEADLINE`). Install Python
dependencies once per machine:

```bash
pip3 install -r "$OSAI_PRIVATE_WORKSPACE/tools/requirements.txt"
```

## Functions

| Function | Purpose |
|---|---|
| `osai-run <slug> [--] <cmd...>` | Log + terminal-style PNG (+ optional window capture) |
| `osai-screenshots-sync` | Copy PNGs to `Report/Attachments/` |
| `osai-report-build` | Sync screenshots + `build-report.sh` |
| `osai-deadline` | Time until submission deadline |
| `osai-preflight` | Toolchain and ground-truth checks |
| `osai-passive <IP>` | Run `passive_recon.sh` (requires `OSAI_KIT_ROOT`) |
| `osai-active <passive.md>` | Run `active_recon.sh` (requires `OSAI_KIT_ROOT`) |
| `osai-analyze <passive.md> <active.md>` | Attack-path analysis → `evidence/raw/` |
| `osai-agent-attack <active.md>` | Run `agent_attack.sh` |
| `osai-gen-shell <port> [iface]` | C# reverse shell + `UpdateService.exe` |
| `osai-http-serve [port]` | Serve `payloads/` (default 8080) |

## `osai-run` evidence capture

For **material, non-interactive** commands (recon scripts, curl probes, analysis),
wrap execution with `osai-run` and a slug from `notes/screenshot-checklist.md`:

```bash
osai-run chain1-01-passive-recon -- nmap -sV -Pn 203.0.113.10
osai-run chain1-02-chat-probe -- curl -sS -m 120 -X POST "http://203.0.113.10/api/chat" ...
```

This writes:

```text
evidence/raw/<slug>-<timestamp>.log
evidence/screenshots/<slug>.png
```

**Interactive steps** (`nc`, reverse shell, portal UI): operator screenshots
manually; record the slug in `targets.md` EVIDENCE.

**Window capture (macOS):** add `--capture-win` or set `OSAI_CAPTURE_WIN=1` in
`.env` — after the PNG, macOS asks you to click the terminal window.

Before `build-report.sh`, run `osai-screenshots-sync`.

## Optional exam kit integration

Set `OSAI_KIT_ROOT` in `.env` to the root of an external course toolkit (for
example, a local clone of an OSAI exam kit). Bootstrap exports paths to recon
scripts and enables `osai-passive`, `osai-active`, and related helpers when the
files exist.

## Shell profile (optional)

Add to `~/.zshrc`:

```bash
alias osai='source "$HOME/osai-private-exam/tools/bootstrap.sh"'
```

Then open a new terminal and run `osai` before each session.

## Local testing

Generate synthetic PNGs with documentation addresses (RFC 5737):

```bash
./tools/generate-sample-screenshots.sh
```

## Related notes

- `notes/workflow.md` — operator vs copilot pipeline
- `notes/screenshot-checklist.md` — per-chain screenshot matrix
