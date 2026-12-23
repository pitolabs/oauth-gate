<p align="center"><img src="docs/hero.svg" alt="OAuth Gate: local sign-in for Caddy and OAuth2 Proxy" width="960"></p>
<p align="center"><a href="https://github.com/pitolabs/oauth-gate/actions/workflows/ci.yml"><img src="https://github.com/pitolabs/oauth-gate/actions/workflows/ci.yml/badge.svg" alt="CI"></a> <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT license"></a></p>

# Welcome to OAuth Gate

Protect a dashboard with OAuth2 Proxy and Caddy without running a shared sign-in server. If a browser opens two tabs while a background request checks the session, the tabs can finish signing in independently and the background request gets a 401.

## What you get

- **Navigation-aware sign-in**: Fetch Metadata separates a page visit from a background request.
- **Parallel sign-ins**: each attempt gets its own CSRF cookie; stale attempts are bounded.
- **Two identity modes**: forward a verified email or check the session without exposing the email.
- **Local access rules**: choose a provider, allowed users and protected paths per service.
- **Reproducible releases**: one commit selects both configuration files and both image digests.

## Quick start

With Docker Compose, Bash, OpenSSL and curl, run the integration example from a release checkout. It uses a local port, requires no provider credentials and tears down its containers on exit.

```sh
git clone --branch v1.0.0 --depth 1 https://github.com/pitolabs/oauth-gate.git
cd oauth-gate
bash test/gate.sh
```

The example exercises sign-in initiation, not an interactive login. For production, supply your own client credentials, an allowlist and an isolated network. The gate adds no service beyond Caddy and OAuth2 Proxy.

## Learn more

| Page | Question |
| --- | --- |
| [Integration guide](docs/guide.md) | How do I install a release, protect routes and roll back? |
| [Contributing](CONTRIBUTING.md) | How do I test and publish a policy change? |
| [Security policy](SECURITY.md) | How do I report a vulnerability privately? |

Pito Labs built OAuth Gate to reuse a login policy without sharing sessions. Contributions are welcome under the [MIT license](LICENSE).
