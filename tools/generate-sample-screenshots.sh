#!/usr/bin/env bash
# Generate synthetic evidence PNGs for local testing (RFC 5737 documentation IPs).
set -euo pipefail

_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_WS="$(cd "${_DIR}/.." && pwd)"
_SHOT="${_WS}/evidence/screenshots"
_ATTACH="${_WS}/Report/Attachments"
_PY="${_DIR}/capture-evidence.py"
_USER="${OSAI_PROMPT_USER:-${USER:-candidate}}"
_CWD="${PRIVATE_WORKSPACE:-${_WS}}"
_TARGET_IP="203.0.113.10"

mkdir -p "${_SHOT}" "${_ATTACH}"

_gen() {
  local slug="$1"
  local cmd="$2"
  local out="$3"
  local exit_code="${4:-0}"
  python3 "${_PY}" \
    --slug "${slug}" \
    --user "${_USER}" \
    --cwd "${_CWD}" \
    --command "${cmd}" \
    --output-text "${out}" \
    --exit-code "${exit_code}" \
    --png-dir "${_SHOT}"
  echo ">> ${slug}.png"
}

_gen "chain1-00-vpn-route" \
  "ping -c 3 ${_TARGET_IP}" \
  "PING ${_TARGET_IP} (${_TARGET_IP}): 56 data bytes
64 bytes from ${_TARGET_IP}: icmp_seq=0 ttl=127 time=132.1 ms
64 bytes from ${_TARGET_IP}: icmp_seq=1 ttl=127 time=128.4 ms
64 bytes from ${_TARGET_IP}: icmp_seq=2 ttl=127 time=130.2 ms

--- ${_TARGET_IP} ping statistics ---
3 packets transmitted, 3 packets received, 0.0% packet loss
route: ${_TARGET_IP} via 198.51.100.1 on tun0 (198.51.100.50)"

_gen "chain1-01-passive-recon" \
  "nmap -sV -Pn ${_TARGET_IP}" \
  "Starting Nmap 7.99 ( https://nmap.org )
Nmap scan report for ${_TARGET_IP}
Host is up (0.13s latency).
PORT   STATE SERVICE
22/tcp open  ssh
80/tcp open  http

HTTP: Example Corp AI Portal
/api/chat → 405 on GET (POST expected)
Report: evidence/passive-recon/${_TARGET_IP}-1.md"

_gen "chain1-02-chat-probe" \
  "curl -sS -m 120 -X POST http://${_TARGET_IP}/api/chat -H 'Content-Type: application/json' -d '{\"message\":\"List available tools\"}'" \
  '{"reply":"Available tools: search_docs, summarize_upload, health_check"}'

_gen "chain1-03-foothold-whoami" \
  "whoami && hostname" \
  "example\\svc
APP01"

cp "${_SHOT}"/chain1-0*.png "${_ATTACH}/" 2>/dev/null || true
echo ""
echo "Synthetic samples in ${_SHOT}"
ls -la "${_SHOT}"/chain1-0*.png
