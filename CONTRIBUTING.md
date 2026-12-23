# Testing and releasing

See the [integration guide](docs/guide.md) for the consumer contract. Run `sh scripts/setup.sh` to enable the privacy hooks and install the locked tools. Use a GitHub noreply identity, documentation domains and reserved example addresses.

- `mise run check` checks secrets, dependencies, workflows and shell scripts.
- `sh test/install.sh` tests the consumer bootstrap against a temporary Git repository, including offline rollback.
- `bash test/gate.sh` starts the two pinned images and exercises both access modes and parallel sign-ins.

Change image pins in `gate/compose.yml`. After checks pass on `main`, tag that exact commit with a new semantic version and publish a GitHub release. Never reuse a tag. Breaking changes to the bootstrap, paths, snippet arguments or security defaults require a major version and migration instructions. Consumers update their tag and commit together and deploy independently.
