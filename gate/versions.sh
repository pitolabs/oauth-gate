#!/bin/sh
# Source from the consumer root; tests use native binaries matching the Compose images.
CADDY_VERSION=$(sed -n 's|^ *image: caddy:\([0-9.]*\)-alpine@sha256:.*|\1|p' oauth-gate/compose.yml)
OAUTH2_PROXY_VERSION=$(sed -n 's|^ *image: quay.io/oauth2-proxy/oauth2-proxy:v\([0-9.]*\)@sha256:.*|\1|p' oauth-gate/compose.yml)
: "${CADDY_VERSION:?missing Caddy image}" "${OAUTH2_PROXY_VERSION:?missing OAuth2 Proxy image}"
