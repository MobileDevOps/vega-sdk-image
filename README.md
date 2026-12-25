![Vega OS Docker Image: build React Native apps for Vega OS on Fire TV with one command](docs/images/social-preview.png)

# Docker image for Vega OS

[![Build](https://github.com/MobileDevOps/vega-sdk-image/actions/workflows/staging.yaml/badge.svg)](https://github.com/MobileDevOps/vega-sdk-image/actions/workflows/staging.yaml)
[![Docker image version](https://img.shields.io/docker/v/mobiledevops/vega-sdk-image?sort=semver&label=version)](https://hub.docker.com/r/mobiledevops/vega-sdk-image/tags)
[![Docker pulls](https://img.shields.io/docker/pulls/mobiledevops/vega-sdk-image)](https://hub.docker.com/r/mobiledevops/vega-sdk-image)
[![License: MIT](https://img.shields.io/github/license/MobileDevOps/vega-sdk-image)](LICENSE)

Build your [Vega OS](https://developer.amazon.com/docs/vega/2.0/vega-get-started.html) app for Fire TV in your CI pipeline, without installing the Vega SDK. The image contains the Vega SDK, the Vega CLI and Node.js, and creates the `.vpkg` packages for all Fire TV architectures with one command.

It works with React Native apps from Amazon's templates, with native Turbo Modules, and with npm, Yarn and pnpm.

## Quick start

Run this in the root folder of your Vega app:

```sh
docker run --rm --platform linux/amd64 \
  -v "$PWD:/home/mobiledevops/app" \
  -v /home/mobiledevops/app/node_modules \
  mobiledevops/vega-sdk-image:2.0.15159 \
  vega-build
```

You get one package per architecture, ready for the Amazon Appstore or `vega run-app`:

```text
build/aarch64-release/myapp_aarch64.vpkg
build/armv7-release/myapp_armv7.vpkg
build/x86_64-release/myapp_x86_64.vpkg
```

The second `-v` keeps the `node_modules` folder of the container in a temporary volume. Your own `node_modules` folder doesn't change, because it can contain programs that only run on your operating system.

### You don't have a Vega app yet?

Create one from Amazon's template with the image:

```sh
docker run --rm --platform linux/amd64 -v "$PWD:/home/mobiledevops/app" \
  mobiledevops/vega-sdk-image:2.0.15159 \
  vega project generate --template helloWorld --name MyApp --packageId com.example.myapp --outputDir myapp
```

## Build your app with `vega-build`

`vega-build` runs all steps from the source code to the packages:

1. Installs the dependencies from your lock file with npm, Yarn or pnpm. This also builds the native code of local Turbo Modules.
2. Runs the `build:release` or `build:debug` script of your `package.json`, which Amazon's templates contain. Without these scripts, it runs `react-native build-vega` for React Native apps and `vega build` for other Vega projects.
3. Lists the created `.vpkg` files

| Command | Result |
|---|---|
| `vega-build` | Release packages for armv7, aarch64 and x86_64 |
| `vega-build --debug` | Debug packages |

| Option | Description |
|---|---|
| `--script <name>` | Uses another script of your `package.json`, for example `build:staging` |
| `--skip-install` | Doesn't install the dependencies |
| `-- <arguments>` | Passes all further arguments to the script or build command, for example `-- --reset-cache` |

You can also run every step yourself. `node`, `npm`, `yarn`, `pnpm`, `npx react-native build-vega` and `vega` work as usual in the image.

## What's inside

| Component | Version |
|---|---|
| Vega SDK | 2.0.15159 |
| Vega CLI | 1.4.10 |
| Node.js | 26.15.1 LTS |
| npm | 11.21.3 |
| Yarn, pnpm | version of your app, via [Corepack](https://github.com/nodejs/corepack) 0.37.0 |
| Base image | Ubuntu 24.04 LTS |

The SDK is in `/opt/vega`. `KEPLER_SDK_PATH` points to it, for tools that still use the old name of the SDK.

The image doesn't contain the Vega Virtual Device. Amazon doesn't support it in Docker, and builds don't need it. Run the virtual device on your own machine to test your app.

### Tags

[Image tags](https://hub.docker.com/r/mobiledevops/vega-sdk-image/tags) follow the Vega SDK version. `latest` points to the most recent release. Use the SDK version of your project in your CI, so that a new release doesn't change your build.

## Use it in your CI

### GitHub Actions

```yaml
# .github/workflows/build.yaml
name: Build

on: push

jobs:
  build:
    runs-on: ubuntu-latest
    container: mobiledevops/vega-sdk-image:2.0.15159
    steps:
      - uses: actions/checkout@v7
      - run: vega-build
      - uses: actions/upload-artifact@v7
        with:
          name: vpkg
          path: build/*-release/*.vpkg
```

[Running jobs in a container](https://docs.github.com/en/actions/how-tos/write-workflows/choose-where-workflows-run/run-jobs-in-a-container)

### GitLab CI/CD

```yaml
# .gitlab-ci.yml
image: mobiledevops/vega-sdk-image:2.0.15159

stages:
  - build

release_build:
  stage: build
  script:
    - vega-build
  artifacts:
    paths:
      - build/*-release/*.vpkg
```

[Docker executor](https://docs.gitlab.com/runner/executors/docker/)

### CircleCI

```yaml
# .circleci/config.yml
version: 2.1

jobs:
  build:
    docker:
      - image: mobiledevops/vega-sdk-image:2.0.15159
    steps:
      - checkout
      - run:
          name: Vega build
          command: vega-build
      - store_artifacts:
          path: build

workflows:
  build:
    jobs:
      - build
```

[Docker execution environment](https://circleci.com/docs/guides/execution-managed/using-docker/)

## Run it on arm64

Amazon publishes the Vega SDK for Linux on x86_64 only, so the image is `linux/amd64` only. CI runners like `ubuntu-latest` run it natively.

On an arm64 machine, Docker has to emulate x86_64, which makes the build several times slower:

- **Docker Desktop on a Mac:** works by default. Add `--platform linux/amd64` to `docker run`.
- **Linux on arm64:** install the emulation once with

  ```sh
  docker run --privileged --rm tonistiigi/binfmt --install amd64
  ```

On a Mac, the Vega SDK for macOS is usually faster than the image.

## Solve common problems

| Message | Solution |
|---|---|
| `No manifest.toml in …` | Run `vega-build` in the root folder of your Vega app, where `manifest.toml` is |
| `npm ci` can only install packages when your `package.json` and `package-lock.json` are in sync | Run `npm install` and commit the changed `package-lock.json` |
| `ERR_PNPM_IGNORED_BUILDS` | pnpm asks you to allow the install scripts of your dependencies. Run `pnpm approve-builds` once and commit the changed file. |
| The image doesn't match the platform of your host | Add `--platform linux/amd64` to `docker run` |

## Development

| Command | Description |
|---|---|
| `make build` | Builds the image |
| `make lint` | Checks the shell scripts with [ShellCheck](https://www.shellcheck.net) |
| `make test` | Builds the image and uses it to create and build a [sample app](test/run.sh) |
| `make run` | Opens a shell in the image |
| `make social-preview` | Renders the [image](docs/images/social-preview.html) at the top of this page with Google Chrome |

Every pull request builds and tests the image. Pushing a Git tag publishes the image to Docker Hub.

Contributions are welcome. Please read the [contributing guide](.github/CONTRIBUTING.md) and the [code of conduct](.github/CODE_OF_CONDUCT.md) first. The [changelog](CHANGELOG.md) lists all changes.

## License

The files in this repository are under the [MIT](LICENSE) license.

The image contains the Vega SDK and the Vega CLI. They are © Amazon.com, Inc. or its affiliates and licensed under the [Program Materials License Agreement](https://developer.amazon.com/support/legal/pml). By using the image, you agree to these terms. This project is not affiliated with Amazon. Amazon, Fire TV and Vega are trademarks of Amazon.com, Inc. or its affiliates.
