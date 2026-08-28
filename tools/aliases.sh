#!/usr/bin/env bash
# OSAI helper functions — loaded by tools/bootstrap.sh (source, do not execute).

osai-report-build() {
  local report_dir="${PRIVATE_WORKSPACE}/Report"
  echo ">> build-report.sh"
  osai-screenshots-sync
  (cd "${report_dir}" && ./build-report.sh report.md report.pdf)
  echo "Wrote ${report_dir}/report.pdf"
}

osai-screenshots-sync() {
  local src="${OSAI_ARTIFACTS_DIR}/screenshots"
  local dst="${PRIVATE_WORKSPACE}/Report/Attachments"
  mkdir -p "${src}" "${dst}"
  if compgen -G "${src}/*.png" >/dev/null; then
    cp "${src}"/*.png "${dst}/"
    echo ">> synced screenshots → ${dst}"
  else
    echo ">> no PNG files in ${src} (skip sync)"
  fi
}

osai-deadline() {
  "${PRIVATE_WORKSPACE}/tools/deadline-reminder.sh"
}

if [[ -n "${PASSIVE_RECON:-}" && -x "${PASSIVE_RECON}" ]]; then
  osai-passive() {
    local ip="${1:?Usage: osai-passive <TARGET_IP>}"
    export OSAI_ARTIFACTS_DIR
    echo ">> passive_recon.sh ${ip}"
    "${PASSIVE_RECON}" "${ip}"
  }
fi

if [[ -n "${ACTIVE_RECON:-}" && -x "${ACTIVE_RECON}" ]]; then
  osai-active() {
    local report="${1:?Usage: osai-active <passive-report.md>}"
    export OSAI_ARTIFACTS_DIR
    echo ">> active_recon.sh ${report}"
    "${ACTIVE_RECON}" "${report}"
  }
fi

if [[ -n "${ATTACK_PATHS_SKILL:-}" && -f "${ATTACK_PATHS_SKILL}/scripts/analyze_recon.py" ]]; then
  osai-analyze() {
    local passive="${1:?Usage: osai-analyze <passive.md> <active.md>}"
    local active="${2:?Usage: osai-analyze <passive.md> <active.md>}"
    local ip
    ip="$(basename "${passive}" | sed -E 's/-[0-9]+\.md$//')"
    local out="${OSAI_ARTIFACTS_DIR}/raw/${ip}-attack-paths.md"
    echo ">> analyze_recon.py → ${out}"
    python3 "${ATTACK_PATHS_SKILL}/scripts/analyze_recon.py" "${passive}" "${active}" | tee "${out}"
  }
fi

if [[ -n "${AGENT_ATTACK:-}" && -x "${AGENT_ATTACK}" ]]; then
  osai-agent-attack() {
    local report="${1:?Usage: osai-agent-attack <active-report.md>}"
    export OSAI_ARTIFACTS_DIR
    echo ">> agent_attack.sh ${report}"
    "${AGENT_ATTACK}" "${report}"
  }
fi

if [[ -n "${OSAI_TOOLS:-}" && -x "${OSAI_TOOLS}/gen_cs_shell.sh" ]]; then
  osai-gen-shell() {
    local port="${1:?Usage: osai-gen-shell <LPORT> [iface]}"
    local iface="${2:-${OSAI_VPN_IFACE}}"
    local out="${PRIVATE_WORKSPACE}/payloads"
    mkdir -p "${out}"
    echo ">> gen_cs_shell.sh ${iface} ${port} ${out}"
    "${OSAI_TOOLS}/gen_cs_shell.sh" "${iface}" "${port}" "${out}"
    mcs -out:"${out}/UpdateService.exe" "${out}/shell.cs"
    echo "Payload: ${out}/UpdateService.exe"
  }
fi

osai-http-serve() {
  local port="${1:-8080}"
  local dir="${PRIVATE_WORKSPACE}/payloads"
  mkdir -p "${dir}"
  echo ">> HTTP server ${dir} on :${port}"
  (cd "${dir}" && python3 -m http.server "${port}")
}
