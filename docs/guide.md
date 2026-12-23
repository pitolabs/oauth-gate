# Protecting a site

This guide connects your own Docker Compose project to the [gate](../README.md). See [Contributing](../CONTRIBUTING.md) for the release checks.

## Install an immutable revision

Review a release checkout. Copy its `scripts/oauth-gate.sh` into your project's `scripts/`, add `/oauth-gate/` and `/.oauth-gate.*/` to `.gitignore`, and commit a root `oauth-gate.lock` containing one line: the release tag, `@` and the full commit hash. Generate it in the release checkout with `printf 'v1.0.0@%s\n' "$(git rev-parse 'v1.0.0^{commit}')"`. The hash, not the label, selects the content. A Renovate regex manager can track `pitolabs/oauth-gate` with `github-tags`, `currentValue` for the tag and `currentDigest` for the commit.

Run `sh scripts/oauth-gate.sh` in a private build directory before validation or packaging. It requires git and tar and caches commits in `$XDG_CACHE_HOME/oauth-gate.git` (default `~/.cache/oauth-gate.git`). Package the installed `oauth-gate/` directory, including its `.revision`; do not rely on `git archive` to include ignored files. No repository connection is required to start the services. Run one installer at a time per build directory.

## Wire Compose

Use [the integration example](../test/compose.yml) for the two `extends` declarations and the read-only mounts. Both services must share an isolated network. Only Caddy should be publicly reachable. Point `OAUTH2_PROXY_TRUSTED_PROXY_IPS` at Caddy's actual fixed address with a host mask, and set `OAUTH2_PROXY_COOKIE_NAME`, `OAUTH2_PROXY_PROVIDER`, `OAUTH2_PROXY_REDIRECT_URL` and any required provider options. Register the exact HTTPS callback at `/oauth2/callback`. Use a private env file for `OAUTH2_PROXY_CLIENT_ID`, `OAUTH2_PROXY_CLIENT_SECRET` and a unique `OAUTH2_PROXY_COOKIE_SECRET`. Mount a nonempty allowlist (one address per line) at `/etc/oauth2-proxy/allowed-emails`.

Cookie refresh defaults to one hour. For a provider without refresh tokens, explicitly decide whether to disable refresh (`OAUTH2_PROXY_COOKIE_REFRESH=0`); the session may then outlive provider revocation. Keep credentials and session cookies separate between sites. Never deploy the test network or the test identity handlers.

## Protect routes

Mount `oauth-gate/oauth.caddy` at `/etc/caddy/oauth-gate/oauth.caddy:ro` and import it after any global options. In this example Caddy terminates HTTPS itself:

```caddyfile
import oauth-gate/oauth.caddy

app.example.org {
    import oauth_endpoints oauth2-proxy:4180
    handle {
        route {
            import oauth_required oauth2-proxy:4180 /oauth2/auth {uri}
            reverse_proxy app:8080
        }
    }
}
```

Use an explicit `route` so Caddy removes client-supplied identity **before** authentication. `oauth_required` copies the verified `X-Auth-Request-Email`; `oauth_session` strips the same header and does not copy it. Use the latter with `OAUTH2_PROXY_SET_XAUTHREQUEST=false` for an application needing no user identity. Do not trust any other client-supplied identity headers. Keep the application inaccessible except through the gate.

The three arguments are the OAuth2 Proxy upstream, the auth URI (optionally with URL-encoded `allowed_emails`) and a return target. Use `{uri}` for relative returns or an HTTPS origin you control. Behind another proxy, accept forwarded headers only from its private address and restrict allowed hosts. Explicit public routes need their own authorization. Clients without `Sec-Fetch-Mode` retain the browser redirect for compatibility.

## Roll out and roll back

Run `docker compose config -q`, validate Caddy with both files mounted, then recreate the two services if either mounted file changed. A replaced file may have a new inode that a running container cannot see. Verify a navigation, a background request, two simultaneous sign-ins, and a denied account. To roll back, restore the previous lock and matching site config, reinstall, repackage and redeploy. Do not move a released tag.
