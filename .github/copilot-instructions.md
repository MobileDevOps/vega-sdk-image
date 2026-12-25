# Copilot Instructions

## Project Overview

Docker image to build Amazon Vega OS apps (Fire TV) with React Native, published as `mobiledevops/vega-sdk-image` on Docker Hub. It contains the Vega CLI, the Vega SDK and Node.js. `capacitor-sdk-image` and `react-native-sdk-image` are sibling projects with the same structure.

The image contains the command `vega-build` (source: `bin/vega-build`). It installs the dependencies and builds the `.vpkg` packages for armv7, aarch64 and x86_64.

## Conventions

- The image is `linux/amd64` only, because Amazon publishes the Linux SDK for x86_64 only.
- Pin every version. Verify downloads with a checksum.
- The Vega Virtual Device is removed from the image. Amazon doesn't support it in Docker.
- `vega-build` has to work with npm, Yarn and pnpm.
- Don't install files that builds need into `$HOME`: GitHub Actions sets another `HOME` in job containers. The SDK is in `/opt/vega`.

## Testing

- `make lint` runs ShellCheck on the shell scripts
- `make test` builds the image, and creates and builds a sample app from Amazon's `helloWorld` template

## Important Context

- The Git tag of a release is the image tag and has to be the Vega SDK version.
- The version numbers are repeated in `README.md`.
- The Vega SDK is licensed by Amazon under the Program Materials License, not under the MIT license of this repository.
