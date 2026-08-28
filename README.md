# OSAI Exam Copilot

Unofficial AI-assisted workflow, evidence discipline, and report tooling for
the OffSec OSAI exam.

I originally built this workflow for my own OSAI exam. It worked well enough
that I decided to clean up the reusable parts and share them with anyone else
preparing for the exam.

The repository contains the instructions, empty templates, and report tooling
from that setup. It does not contain exam solutions, target data, credentials,
flags, screenshots, or private reports.

## What is included

- `AGENTS.md`: platform-neutral operating instructions for coding agents.
- `CLAUDE.md`: Claude Code entry point and session behavior.
- `templates/`: private ledgers, report templates, and operator notes copied
  into an exam workspace.
- `tools/`: workstation bootstrap, evidence capture, and deadline helpers.
- `report/`: Pandoc, Tectonic, and Eisvogel PDF build tooling.
- `examples/`: synthetic finding demonstrating expected report structure.

## Safety model

Use two repositories:

1. Keep this public toolkit clean and read-only during the exam.
2. Copy its templates into a separate private workspace.

Never push exam material back into this repository. Access to examination
content does not grant permission to publish it.

## Quick start

Create a private workspace outside this repository:

```bash
export OSAI_PRIVATE_WORKSPACE="$HOME/osai-private-exam"
mkdir -p "$OSAI_PRIVATE_WORKSPACE"/{evidence/{raw,screenshots,passive-recon,active-recon,agent-attack},artifacts,tools,payloads,notes,Report/Attachments}

cp AGENTS.md "$OSAI_PRIVATE_WORKSPACE/AGENTS.md"
cp CLAUDE.md "$OSAI_PRIVATE_WORKSPACE/CLAUDE.md"
cp .env.example "$OSAI_PRIVATE_WORKSPACE/.env"
cp -R tools/* "$OSAI_PRIVATE_WORKSPACE/tools/"
cp templates/targets.md "$OSAI_PRIVATE_WORKSPACE/targets.md"
cp templates/credentials.md "$OSAI_PRIVATE_WORKSPACE/credentials.md"
cp templates/timeline.md "$OSAI_PRIVATE_WORKSPACE/timeline.md"
cp templates/notes/* "$OSAI_PRIVATE_WORKSPACE/notes/"
cp templates/report.md "$OSAI_PRIVATE_WORKSPACE/Report/report.md"
cp report/build-report.sh report/eisvogel.latex "$OSAI_PRIVATE_WORKSPACE/Report/"
chmod +x "$OSAI_PRIVATE_WORKSPACE"/tools/*.sh "$OSAI_PRIVATE_WORKSPACE"/tools/*.py "$OSAI_PRIVATE_WORKSPACE/Report/build-report.sh"
pip3 install -r "$OSAI_PRIVATE_WORKSPACE/tools/requirements.txt"
```

Edit the candidate configuration at the top of the private `AGENTS.md` and `.env`
before the exam starts. Then load the workstation helpers:

```bash
source "$OSAI_PRIVATE_WORKSPACE/tools/bootstrap.sh"
osai-preflight
```

## Workstation tools

The `tools/` directory provides evidence capture and report packaging helpers:

- `bootstrap.sh` — environment exports, pre-flight checks, helper functions
- `osai-run` — transcript + terminal-style PNG for non-interactive commands
- `capture-evidence.py` — PNG renderer used by `osai-run`
- `deadline-reminder.sh` — time remaining until submission
- `generate-sample-screenshots.sh` — synthetic PNGs for local testing

See `tools/README.md` for the full function list. Set `OSAI_KIT_ROOT` in `.env`
when integrating an external course toolkit for recon scripts.

## Model and agent compatibility

Models and agent runtimes change constantly. Re-evaluate the available models
before each exam instead of treating any recommendation as permanent. During
the exam that produced this workflow, Codex with **GPT-5.6 SOL** was the
primary operator and performed best for this use case. Claude Code with a
capable Claude model is also a practical option, as are other agents that can
reliably edit files, preserve long-running state, and follow project-level
instructions.

`AGENTS.md` is the canonical, platform-neutral instruction set. Place its full
contents in the project instruction file that the selected agent reads most
reliably. Do not assume that every agent automatically discovers or follows an
`AGENTS.md` reference.

| Agent | Preferred project instruction file |
|---|---|
| Codex | `AGENTS.md` |
| Claude Code | `CLAUDE.md` |
| Gemini CLI | `GEMINI.md` |
| GitHub Copilot | `.github/copilot-instructions.md` |
| Other agents | The tool's documented repository-level instruction file |

For example, when preparing a private Claude Code workspace, merge the full
contents of `AGENTS.md` into `CLAUDE.md`. The supplied `CLAUDE.md` is a concise
entry point, but copying the complete rules into the native file is safer for
a time-limited exam. Keep one canonical source and repeat this synchronization
after changing the rules so the files do not drift.

## Required local tools

The report builder expects:

- Pandoc
- Tectonic
- 7-Zip for final packaging
- Liberation Serif, Sans, and Mono fonts

Build the report from the private `Report` directory:

```bash
./build-report.sh report.md
```

The final PDF still requires manual visual inspection. Check every screenshot,
code block, table, page break, and finding before packaging.

## Suggested agent skills

- [Humanizer](https://github.com/blader/humanizer): final prose cleanup after
  evidence and technical content are complete.
- [Caveman](https://github.com/juliusbrussee/caveman): concise, time-sensitive
  operator communication during exploitation.

`AGENTS.md` defines where these skills are safe to use. Neither skill may
change commands, code, raw output, credentials, flags, hashes, or evidence.

## Repository contents

```text
.
|-- AGENTS.md
|-- CLAUDE.md
|-- README.md
|-- .env.example
|-- templates/
|   |-- credentials.md
|   |-- report.md
|   |-- targets.md
|   |-- timeline.md
|   `-- notes/
|       |-- workflow.md
|       `-- screenshot-checklist.md
|-- tools/
|   |-- bootstrap.sh
|   |-- osai-run.sh
|   |-- capture-evidence.py
|   |-- deadline-reminder.sh
|   |-- generate-sample-screenshots.sh
|   |-- requirements.txt
|   `-- README.md
|-- report/
|   |-- build-report.sh
|   `-- eisvogel.latex
|-- examples/
|   `-- sanitized-finding.md
`-- evidence/
    `-- .gitkeep
```

## Disclaimer

This is my personal, unofficial project, shared with the community in case the
workflow is useful to other candidates. It is not affiliated with or endorsed
by OffSec. Candidates must follow the current exam guide and any written
clarification supplied directly by OffSec.

## License

Original repository content is released under the MIT License. The bundled
Eisvogel template retains its upstream BSD-style license and copyright notice.
See `THIRD_PARTY_NOTICES.md`.
