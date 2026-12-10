#!/usr/bin/env bash
# Start a local production-mode host and only check process liveness.
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
project="$root/FootballManagement.WebApı/FootballManagement.WebApi.csproj"
engine="${DOTNET_BIN:-dotnet}"
tmp="$(mktemp -d)"
pid=
cleanup() {
  if [[ -n "$pid" ]]; then
    kill "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
  fi
  rm -rf -- "$tmp"
}
trap cleanup EXIT

"$engine" build "$project" --output "$tmp/build"
export ASPNETCORE_ENVIRONMENT=Production
export DOTNET_ENVIRONMENT=Production
"$engine" "$tmp/build/FootballManagement.WebApi.dll" \
  --contentRoot "$(dirname -- "$project")" --urls http://127.0.0.1:0 \
  --ConnectionStrings:SqlCon= \
  >"$tmp/host.log" 2>&1 &
pid=$!

url=
for ((i=0; i<100; i++)); do
  url="$(sed -n -E 's/.*Now listening on: (http:\/\/127\.0\.0\.1:[0-9]+)$/\1/p' "$tmp/host.log" | head -1)"
  if [[ -n "$url" ]]; then break; fi
  if ! kill -0 "$pid" 2>/dev/null; then break; fi
  sleep 0.1
done
if [[ -z "$url" ]]; then
  echo 'Local host did not start.' >&2
  exit 1
fi

code="$(curl --noproxy '*' --max-time 5 --fail --silent --show-error --output "$tmp/body" --write-out '%{http_code}' "$url/healthz")"
[[ "$code" == 200 && "$(cat "$tmp/body")" == Healthy ]] || { echo 'Unexpected health response.' >&2; exit 1; }
printf '%s\n' 'PASS: /healthz returns 200 Healthy without connecting to external services.'
