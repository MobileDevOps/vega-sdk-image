# Contributing

Thank you for your interest in contributing! Please follow the [code of conduct](CODE_OF_CONDUCT.md).

## Development setup

You need Docker, `make` and [ShellCheck](https://www.shellcheck.net). The image is `linux/amd64` only. On an arm64 Mac, Docker Desktop emulates it, which makes `make test` take 30 minutes or more.

1. Fork and clone the repository
2. Create a branch from `master`
3. Check the shell scripts: `make lint`
4. Build the image and the sample app: `make test`

## Update the versions

1. Find the newest SDK with `vega sdk list-remote` and set `VEGA_SDK_VERSION` in the [Dockerfile](../Dockerfile).
2. Set `VEGA_CLI_VERSION` and `VEGA_CLI_CHECKSUM` to the first entry of `curl -s "https://k-artifactory-external.labcollab.net/artifactory/api/kpm/kpm-default-prod-local/metadata/KeplerVersionManager?platform=linux-x86_64" | jq '.versions[0] | {version, sha_checksum}'`.
3. Set `NODE_VERSION` to the newest LTS version, and `NODE_CHECKSUM` to the `linux-x64.tar.gz` value of `https://nodejs.org/dist/v<version>/SHASUMS256.txt`.
4. Run `make test`.
5. Update the versions in `README.md` and `CHANGELOG.md`.

## Pull requests

- Discuss larger changes in an issue first
- Add your change to `CHANGELOG.md` under `[Unreleased]`
- The shell scripts have to pass `make lint`
- The image has to build and pass `make test`

## Release

Maintainers push a Git tag with the Vega SDK version, for example `2.0.15159`. The release workflow publishes the image with this tag and as `latest` to Docker Hub.
