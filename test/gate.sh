#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
TEST_COOKIE_SECRET=$(openssl rand -base64 24)
export TEST_COOKIE_SECRET
export COMPOSE_PROJECT_NAME=gate-test-$$
work=$(mktemp -d)
trap 'docker compose down -v; rm -rf "$work"' EXIT
docker compose up -d --wait
base=http://$(docker compose port caddy 8080)
get() { curl --silent --show-error --max-time 8 -H 'X-Auth-Request-Email: forged@example.org' "$@"; }
expect() {
  local want=$1 got; shift
  got=$(get -o /dev/null -w '%{http_code}:%header{location}' "$@")
  [[ $got == "$want" ]] || { echo "got $got, expected $want" >&2; exit 1; }
}
curl -fsS --retry 8 --retry-connrefused --retry-delay 1 "$base/oauth2/ping" >/dev/null
expect 200: "$base/health"
for path in /private /session; do
  for mode in cors no-cors websocket same-origin; do expect 401: -H "Sec-Fetch-Mode: $mode" "$base$path"; done
  expect "302:/oauth2/start?rd=https://127.0.0.1$path" -H 'Sec-Fetch-Mode: navigate' "$base$path"
  expect "302:/oauth2/start?rd=https://127.0.0.1$path" "$base$path"
done
expect 403: "$base/identity"
[[ $(get --cookie test=allowed "$base/identity") == alex@example.org ]]
[[ $(get --cookie test=session "$base/anonymous") == user: ]]
start() {
  get -D "$work/$1" -o /dev/null "$base/oauth2/start?rd=/$1"
  grep -qi '^location: https://accounts.google.com/' "$work/$1"
  grep -Ei '^set-cookie: _example_.*_csrf=.*HttpOnly.*Secure' "$work/$1" | cut -d= -f1 > "$work/$1.name"
}
start first & first=$!
start second & second=$!
wait "$first"; wait "$second"
! cmp -s "$work/first.name" "$work/second.name" || { echo 'CSRF cookie collision' >&2; exit 1; }
echo 'PASS: navigation, background, allowlist, identity, session-only and parallel CSRF cookies'
