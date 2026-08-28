#!/usr/bin/env bash
# Run a command, save transcript + auto-generated evidence PNG.
# Loaded as osai-run() by bootstrap; executable standalone.

_osai_run_impl() {
  local _osai_run_slug=""
  local _osai_run_no_png=0
  local _osai_run_capture_win="${OSAI_CAPTURE_WIN:-0}"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --no-png) _osai_run_no_png=1; shift ;;
      --capture-win) _osai_run_capture_win=1; shift ;;
      --no-capture-win) _osai_run_capture_win=0; shift ;;
      --) shift; break ;;
      -*)
        echo "Unknown option: $1" >&2
        return 2
        ;;
      *)
        if [[ -z "${_osai_run_slug}" ]]; then
          _osai_run_slug="$1"
          shift
        else
          break
        fi
        ;;
    esac
  done

  if [[ -z "${_osai_run_slug}" || $# -eq 0 ]]; then
    echo "Usage: osai-run <slug> [--no-png] [--capture-win] [--] <command...>" >&2
    return 2
  fi

  : "${PRIVATE_WORKSPACE:?source tools/bootstrap.sh first}"
  : "${OSAI_ARTIFACTS_DIR:?source tools/bootstrap.sh first}"

  local _tools_dir _raw_dir _shot_dir _ts _stamp _log _tmp _cmd_printable _cwd _exit _png _win_png
  if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
    _tools_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  elif [[ -n "${ZSH_VERSION:-}" ]]; then
    _tools_dir="$(cd "$(dirname "${(%):-%x}")" && pwd)"
  else
    _tools_dir="$(cd "$(dirname "$0")" && pwd)"
  fi

  _raw_dir="${OSAI_ARTIFACTS_DIR}/raw"
  _shot_dir="${OSAI_ARTIFACTS_DIR}/screenshots"
  _ts="$(date '+%Y-%m-%d %H:%M:%S')"
  _stamp="$(date '+%Y%m%d-%H%M%S')"
  _log="${_raw_dir}/${_osai_run_slug}-${_stamp}.log"
  _tmp="${_raw_dir}/.${_osai_run_slug}-${_stamp}.out"

  mkdir -p "${_raw_dir}" "${_shot_dir}"

  _cmd_printable="$*"
  _cwd="$(pwd)"
  _user="${OSAI_PROMPT_USER:-${USER:-candidate}}"
  _short_cwd="${_cwd/#${HOME}/\~}"
  _exit=0

  {
    echo "# ${_osai_run_slug}"
    echo "time: ${_ts}"
    echo "cwd: ${_cwd}"
    echo ""
    echo "${_user} in ${_short_cwd} λ ${_cmd_printable}"
    echo ""
  } >"${_log}"

  set +e
  "$@" 2>&1 | tee -a "${_tmp}"
  if [[ -n "${ZSH_VERSION:-}" ]]; then
    _exit=${pipestatus[1]:-$?}
  else
    _exit=${PIPESTATUS[0]:-$?}
  fi
  set -e

  {
    echo ""
    echo "exit: ${_exit}"
  } >>"${_log}"
  cat "${_tmp}" >>"${_log}"
  rm -f "${_tmp}"

  _png="${_shot_dir}/${_osai_run_slug}.png"

  if [[ "${_osai_run_no_png}" -eq 0 ]]; then
    python3 "${_tools_dir}/capture-evidence.py" \
      --slug "${_osai_run_slug}" \
      --user "${_user}" \
      --command "${_cmd_printable}" \
      --cwd "${_cwd}" \
      --exit-code "${_exit}" \
      --output-file "${_log}" \
      --log "${_log}" \
      --png-dir "${_shot_dir}" \
      --timestamp "${_ts}" >/dev/null
    echo ">> evidence: ${_log}"
    echo ">> screenshot: ${_png}"
  else
    echo ">> evidence: ${_log}"
  fi

  if [[ "${_osai_run_capture_win}" -eq 1 ]] && command -v screencapture >/dev/null 2>&1; then
    _win_png="${_shot_dir}/${_osai_run_slug}-window.png"
    screencapture -o -w "${_win_png}" || true
    echo ">> window capture: ${_win_png} (click target window)"
  fi

  return "${_exit}"
}

osai-run() {
  _osai_run_impl "$@"
}
