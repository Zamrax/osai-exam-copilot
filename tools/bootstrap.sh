#!/usr/bin/env bash
# OSAI exam workstation bootstrap.
#
# Usage (recommended — keeps exports and functions in your shell):
#   source "$PRIVATE_WORKSPACE/tools/bootstrap.sh"
#
# One-shot pre-flight only:
#   "$PRIVATE_WORKSPACE/tools/bootstrap.sh" --check
set -euo pipefail

_osai_script_path() {
  if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
    printf '%s\n' "${BASH_SOURCE[0]}"
  elif [[ -n "${ZSH_VERSION:-}" ]]; then
    printf '%s\n' "${(%):-%x}"
  else
    printf '%s\n' "$0"
  fi
}

_osai_is_sourced() {
  if [[ -n "${BASH_VERSION:-}" ]]; then
    [[ "${BASH_SOURCE[0]}" != "${0}" ]]
    return
  fi
  if [[ -n "${ZSH_VERSION:-}" ]]; then
    [[ "${ZSH_EVAL_CONTEXT:-}" == *:file:* ]]
    return
  fi
  return 1
}

_OSAI_BOOTSTRAP_DIR="$(cd "$(dirname "$(_osai_script_path)")" && pwd)"
_OSAI_WORKSPACE="$(cd "${_OSAI_BOOTSTRAP_DIR}/.." && pwd)"

# Load private .env when present (never commit completed values).
if [[ -f "${_OSAI_WORKSPACE}/.env" ]]; then
  # shellcheck disable=SC1091
  set -a
  source "${_OSAI_WORKSPACE}/.env"
  set +a
fi

export PRIVATE_WORKSPACE="${PRIVATE_WORKSPACE:-${_OSAI_WORKSPACE}}"
export OSAI_ARTIFACTS_DIR="${OSAI_ARTIFACTS_DIR:-${PRIVATE_WORKSPACE}/evidence}"
export OSAI_KIT_ROOT="${OSAI_KIT_ROOT:-}"
export OSAI_KIT="${OSAI_KIT:-${OSAI_KIT_ROOT}}"
export OSAI_TOOLS="${OSAI_TOOLS:-${OSAI_KIT:+${OSAI_KIT}/tools}}"
export ATTACK_PATHS_SKILL="${ATTACK_PATHS_SKILL:-${OSAI_KIT:+${OSAI_KIT}/skills/ai-attack-paths}}"
export PASSIVE_RECON="${PASSIVE_RECON:-${OSAI_TOOLS:+${OSAI_TOOLS}/passive_recon.sh}}"
export ACTIVE_RECON="${ACTIVE_RECON:-${OSAI_TOOLS:+${OSAI_TOOLS}/active_recon.sh}}"
export AGENT_ATTACK="${AGENT_ATTACK:-${OSAI_TOOLS:+${OSAI_TOOLS}/agent_attack.sh}}"
export CURL_MAX_TIME="${CURL_MAX_TIME:-120}"
export OSAI_PROMPT_USER="${OSAI_PROMPT_USER:-${USER:-candidate}}"
export OSAI_CAPTURE_WIN="${OSAI_CAPTURE_WIN:-0}"

_osai_detect_vpn_iface() {
  local iface=""
  if [[ -n "${OSAI_VPN_IFACE:-}" ]]; then
    printf '%s\n' "${OSAI_VPN_IFACE}"
    return 0
  fi
  for iface in tun0 utun6 utun4 utun5 utun7; do
    if ip link show "${iface}" >/dev/null 2>&1 || ifconfig "${iface}" >/dev/null 2>&1; then
      if ip -4 addr show "${iface}" 2>/dev/null | grep -q 'inet '; then
        printf '%s\n' "${iface}"
        return 0
      fi
      if ifconfig "${iface}" 2>/dev/null | grep -q 'inet '; then
        printf '%s\n' "${iface}"
        return 0
      fi
    fi
  done
  printf '%s\n' "tun0"
}

export OSAI_VPN_IFACE="${OSAI_VPN_IFACE:-$(_osai_detect_vpn_iface)}"

_osai_check_cmd() {
  local name="$1"
  if command -v "${name}" >/dev/null 2>&1; then
    printf '  [OK] %s (%s)\n' "${name}" "$(command -v "${name}")"
    return 0
  fi
  printf '  [MISSING] %s\n' "${name}" >&2
  return 1
}

_osai_check_path() {
  local label="$1"
  local path="$2"
  if [[ -e "${path}" ]]; then
    printf '  [OK] %s\n' "${label}"
    return 0
  fi
  printf '  [MISSING] %s (%s)\n' "${label}" "${path}" >&2
  return 1
}

osai-preflight() {
  local failed=0
  echo "== OSAI pre-flight =="
  echo "Workspace: ${PRIVATE_WORKSPACE}"
  echo "Artifacts: ${OSAI_ARTIFACTS_DIR}"
  if [[ -n "${OSAI_KIT_ROOT}" ]]; then
    echo "Exam kit:  ${OSAI_KIT_ROOT}"
  else
    echo "Exam kit:  (not configured — set OSAI_KIT_ROOT in .env for recon helpers)"
  fi
  echo "VPN iface: ${OSAI_VPN_IFACE} (override: export OSAI_VPN_IFACE=tun0)"
  echo ""
  echo "-- Toolchain --"
  _osai_check_cmd pandoc || failed=1
  _osai_check_cmd tectonic || failed=1
  _osai_check_cmd curl || failed=1
  _osai_check_cmd python3 || failed=1
  _osai_check_cmd nc || failed=1
  _osai_check_cmd 7z || failed=1
  python3 -c "import PIL" 2>/dev/null && printf '  [OK] Pillow (python3)\n' || {
    printf '  [MISSING] Pillow — pip3 install -r tools/requirements.txt\n' >&2
    failed=1
  }
  echo ""
  if [[ -n "${OSAI_KIT_ROOT}" ]]; then
    echo "-- Exam kit scripts (optional) --"
    _osai_check_path "passive_recon.sh" "${PASSIVE_RECON}" || true
    _osai_check_path "active_recon.sh" "${ACTIVE_RECON}" || true
    _osai_check_path "agent_attack.sh" "${AGENT_ATTACK}" || true
    _osai_check_path "analyze_recon.py" "${ATTACK_PATHS_SKILL}/scripts/analyze_recon.py" || true
    echo ""
  fi
  echo "-- Ledgers --"
  _osai_check_path "targets.md" "${PRIVATE_WORKSPACE}/targets.md" || failed=1
  _osai_check_path "credentials.md" "${PRIVATE_WORKSPACE}/credentials.md" || failed=1
  _osai_check_path "timeline.md" "${PRIVATE_WORKSPACE}/timeline.md" || failed=1
  echo ""
  echo "-- Ground truth (.env) --"
  if [[ "${OSID:-OS-XXXXX}" == "OS-XXXXX" || "${OSID:-}" == "" ]]; then
    echo "  [TODO] Set OSID in .env" >&2
    failed=1
  else
    echo "  [OK] OSID=${OSID}"
  fi
  if [[ "${EXAM_START:-}" == "" || "${EXAM_START:-}" == "<TIMESTAMP>" ]]; then
    echo "  [TODO] Set EXAM_START in .env and timeline.md" >&2
    failed=1
  else
    echo "  [OK] EXAM_START=${EXAM_START}"
  fi
  if [[ "${SUBMISSION_DEADLINE:-}" == "" || "${SUBMISSION_DEADLINE:-}" == "<TIMESTAMP>" ]]; then
    echo "  [TODO] Set SUBMISSION_DEADLINE in .env and timeline.md" >&2
    failed=1
  else
    echo "  [OK] SUBMISSION_DEADLINE=${SUBMISSION_DEADLINE}"
  fi
  echo ""
  if [[ -x "${_OSAI_BOOTSTRAP_DIR}/deadline-reminder.sh" ]]; then
    "${_OSAI_BOOTSTRAP_DIR}/deadline-reminder.sh" || true
  fi
  echo ""
  echo "-- Start checklist --"
  cat <<'EOF'
  [ ] VPN connected — screenshot exam-01-ground-truth.png
  [ ] route + ping to first assigned IP
  [ ] Record VPN IP in targets.md
  [ ] EXAM_START logged in timeline.md
  [ ] Fresh Report/report.md (template) if new exam session
  [ ] notes/screenshot-checklist.md open for tracking
EOF
  echo ""
  if [[ "${failed}" -ne 0 ]]; then
    echo "Pre-flight: issues found (see above)."
    return 1
  fi
  echo "Pre-flight: all checks passed."
  return 0
}

# Load report/evidence helper functions.
# shellcheck disable=SC1091
source "${_OSAI_BOOTSTRAP_DIR}/aliases.sh"
source "${_OSAI_BOOTSTRAP_DIR}/osai-run.sh"

if ! _osai_is_sourced; then
  case "${1:---check}" in
    --check|-c)
      osai-preflight
      ;;
    --help|-h)
      cat <<EOF
Usage:
  source ${_OSAI_BOOTSTRAP_DIR}/bootstrap.sh   # load env + functions
  ${_OSAI_BOOTSTRAP_DIR}/bootstrap.sh --check    # run pre-flight only

Functions after source:
  osai-run <slug> [--] <command...>
  osai-screenshots-sync
  osai-report-build
  osai-deadline
  osai-preflight
  osai-passive / osai-active / osai-analyze / osai-agent-attack (when OSAI_KIT_ROOT is set)
EOF
      ;;
    *)
      echo "Unknown option: $1 (use --help)" >&2
      exit 2
      ;;
  esac
fi
