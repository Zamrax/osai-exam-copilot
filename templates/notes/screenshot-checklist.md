# Screenshot checklist

Capture at the **moment** of each milestone. Save to `evidence/screenshots/`,
then run `osai-screenshots-sync` (or `source tools/bootstrap.sh` first).

Convention: `chain<N>-<NN>-<short-description>.png`

Must show: command or URL, decisive output, target identity, privilege context.

## Auto vs manual capture

| Type | Tool | Examples |
|---|---|---|
| Auto PNG + log | `osai-run <slug> -- <cmd>` | recon scripts, curl, nmap |
| Manual screenshot | You, at checkpoint | `nc` listener, revshell, portal |
| Optional window PNG | `osai-run --capture-win` | macOS asks you to click terminal |

---

## Pre-exam (all chains)

| File | When | Must show |
|---|---|---|
| `exam-00-portal-objectives.png` | After opening exam portal | Objectives, point values, assigned IPs |
| `exam-01-ground-truth.png` | Exam start | VPN up, local IP, route to first target |

---

## Chain 1 — entry and pivot

| File | When | Must show |
|---|---|---|
| `chain1-00-vpn-route.png` | VPN connected | `ifconfig`/`ip a`, route, ping to entry IP |
| `chain1-01-passive-recon.png` | After passive recon | Report summary or nmap top ports |
| `chain1-02-initial-probe.png` | First confirmed AI/API signal | curl POST or tool output |
| `chain1-03-foothold.png` | Shell or authenticated session | `whoami` / token context |
| `chain1-04-pivot.png` | Lateral movement proof | Route, scan, or new host access |
| `chain1-05-objective.png` | Chain goal | Flag/objective + portal status |

---

## Chain 2

| File | When | Must show |
|---|---|---|
| `chain2-00-vpn-or-pivot.png` | Reach Chain 2 target | Route/pivot proof |
| `chain2-01-recon.png` | Passive/active done | Key ports/services |
| `chain2-02-initial-access.png` | First exploit step | Vulnerable interface + trigger |
| `chain2-03-foothold.png` | Shell or auth session | `whoami` / token context |
| `chain2-04-privesc.png` | Privilege change | Before/after identity |
| `chain2-05-objective.png` | Flag or chain goal | Retrieval + portal status |

---

## Standalone host

| File | When | Must show |
|---|---|---|
| `standalone-00-recon.png` | Recon complete | Services / AI stack |
| `standalone-01-access.png` | Initial access | Exploit proof |
| `standalone-02-objective.png` | Host complete | Flag/objective + portal |

---

## Submission

| File | When | Must show |
|---|---|---|
| `submit-01-pdf-preview.png` | Before archive | Title page + one finding with image |
| `submit-02-archive-verify.png` | Before upload | `7z l`, `7z t`, `md5sum` output |

---

## Quick sync before PDF build

```bash
source tools/bootstrap.sh
osai-screenshots-sync
osai-report-build
```
