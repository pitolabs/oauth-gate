#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export XDG_CACHE_HOME="$work/cache"
mkdir -p "$work/site/scripts" "$work/upstream"
cp scripts/oauth-gate.sh "$work/site/scripts/"
cp -R gate LICENSE "$work/upstream/"
cd "$work/upstream"
git init -q
git config user.name Example
git config user.email dev@example.org
git add gate LICENSE
git commit -qm first
first=$(git rev-parse HEAD)
echo '# second version' >>gate/oauth.caddy
git commit -qam second
second=$(git rev-parse HEAD)
cd ../site
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0="url.file://$work/upstream.insteadOf" GIT_CONFIG_VALUE_0=https://github.com/pitolabs/oauth-gate.git
umask 077
install_pin() {
  printf '%s@%s\n' "$1" "$2" >oauth-gate.lock
  sh scripts/oauth-gate.sh
  test "$(cat oauth-gate/.revision)" = "$2"
  test "$(git -C ../upstream show "$2:gate/oauth.caddy")" = "$(cat oauth-gate/oauth.caddy)"
}
install_pin v1.0.0 "$first"
# shellcheck source=/dev/null
. ./oauth-gate/versions.sh
test -n "$CADDY_VERSION" && test -n "$OAUTH2_PROXY_VERSION"
install_pin v1.1.0 "$second"
rm -rf ../upstream/.git
printf 'invalid\n' >> oauth-gate/oauth.caddy
printf 'v1.0.0@%s\n' "$first" >oauth-gate.lock
sh scripts/oauth-gate.sh
! grep -qE 'invalid|second version' oauth-gate/oauth.caddy || exit 1
for pin in main '-h' "v1.0.0@$first extra" "v1.0.0@$first$(printf '\nother')" "v1.0.0@0000000000000000000000000000000000000000"; do
  echo "$pin" >oauth-gate.lock
  if sh scripts/oauth-gate.sh 2>/dev/null; then echo 'accepted an invalid pin' >&2; exit 1; fi
  test "$(cat oauth-gate/.revision)" = "$first"
done
echo 'PASS: install, upgrade, offline rollback and rejection without replacing the last working package'
