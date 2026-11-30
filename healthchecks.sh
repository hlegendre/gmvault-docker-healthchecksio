healthchecks_url=${GMVAULT_HEALTHCHECKSIO_URL:-}
if [[ -z "$healthchecks_url" && -n "${GMVAULT_HEALTHCHECKSIO_UUID:-}" ]]; then
  healthchecks_url="https://hc-ping.com/${GMVAULT_HEALTHCHECKSIO_UUID}"
fi

healthchecks_ping() {
  local suffix=$1
  shift
  local url=$healthchecks_url
  if [[ -n "$suffix" ]]; then
    # Insert the status suffix before any query string or fragment.
    local base_url=${url%%[?#]*}
    url="${base_url%/}${suffix}${url#"$base_url"}"
  fi
  curl -fsS -m 10 --retry 5 -o /dev/null --globoff "$@" --url "$url"
}

healthchecks_on_failure() {
  echo "Sync interrupted or in error"
  healthchecks_ping /fail || true
  exit 1
}

if [[ -n "$healthchecks_url" ]]; then
  set -eE -o pipefail
  trap healthchecks_on_failure ERR SIGINT SIGTERM
  healthchecks_ping /start
fi
