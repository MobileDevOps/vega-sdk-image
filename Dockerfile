# The Vega SDK exists for Linux on x86_64 only, so the image is amd64 only. Ubuntu 24.04,
# because the tar of newer releases fails when arm64 hosts emulate x86_64.
FROM ubuntu:24.04

LABEL maintainer="messeb"

# https://developer.amazon.com/docs/vega/2.0/sdk-manager.html
ENV VEGA_SDK_VERSION="2.0.15159"
# Vega CLI, which installs the SDK and runs the builds
ENV VEGA_CLI_VERSION="1.4.10"
ENV VEGA_CLI_CHECKSUM="e90583f76d9e6cbebc785d678ce09b3281aa84ee58fff41c72145fc30585c8fa"

# https://nodejs.org/dist/
ENV NODE_VERSION="26.15.1"
ENV NODE_CHECKSUM="1866b4e5a0116e006cdffd40c32980429760613406df18fa5e8900efd0a662cd"

# Corepack provides Yarn and pnpm in the version of the "packageManager" field of the app.
# It must not ask before a download and not add the field to the package.json of the app.
ENV COREPACK_VERSION="0.37.0"
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT="0"
ENV COREPACK_ENABLE_AUTO_PIN="0"

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG="C.UTF-8"

# The SDK is outside of $HOME: GitHub Actions sets another HOME in job containers
ENV VEGA_DIR="/opt/vega"
ENV VEGA_CONFIG_FILE="$VEGA_DIR/config.json"
ENV KEPLER_SDK_PATH="$VEGA_DIR/sdk/vega-sdk/main/$VEGA_SDK_VERSION"
ENV PATH="$VEGA_DIR/bin:$PATH"

# Build tools, and en_US.UTF-8 for the SDK installer
RUN apt-get -qq update \
    && apt-get -qqy --no-install-recommends install \
    build-essential \
    ca-certificates \
    curl \
    file \
    git \
    jq \
    locales \
    lz4 \
    python3 \
    unzip \
    xz-utils \
    zip \
    zstd \
    && sed -i 's/^# *en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen \
    && locale-gen > /dev/null \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js with npm
RUN curl -fsSL "https://nodejs.org/dist/v$NODE_VERSION/node-v$NODE_VERSION-linux-x64.tar.gz" > /tmp/node.tar.gz \
    && echo "$NODE_CHECKSUM /tmp/node.tar.gz" | sha256sum -c \
    && tar -xzf /tmp/node.tar.gz -C /usr/local --strip-components=1 --no-same-owner \
       --exclude="*/CHANGELOG.md" --exclude="*/LICENSE" --exclude="*/README.md" \
    && rm /tmp/node.tar.gz \
    && npm install --global "corepack@$COREPACK_VERSION" \
    && corepack enable \
    && npm cache clean --force \
    && node --version

# Install the Vega CLI and the SDK, the way Amazon describes it for CI. The Vega Virtual
# Device is removed: Amazon doesn't support it in Docker, and builds don't need it.
RUN mkdir -p "$VEGA_DIR/bin" \
    && curl -fsSL "https://kepler-static-artifacts.kepler.labcollab.net/$(echo "$VEGA_CLI_CHECKSUM" | cut -c1-2)/$VEGA_CLI_CHECKSUM" > /tmp/vega.tar.gz \
    && echo "$VEGA_CLI_CHECKSUM /tmp/vega.tar.gz" | sha256sum -c \
    && tar -xzf /tmp/vega.tar.gz -C "$VEGA_DIR/bin" --no-same-owner \
    && rm /tmp/vega.tar.gz \
    && export NONINTERACTIVE=true HOME="$VEGA_DIR/home" \
    && vega sdk config setup --component-path "$VEGA_DIR/sdk" --non-interactive \
    && vega sdk install "$VEGA_SDK_VERSION" --non-interactive \
    && rm -rf "$KEPLER_SDK_PATH/vvd/images" "$KEPLER_SDK_PATH/vvd/instances" "$KEPLER_SDK_PATH/logs" "$HOME" \
    && vega --version

# Builds the app in the current folder, see vega-build --help
COPY bin/vega-build /usr/local/bin/vega-build

ENV HOME="/home/mobiledevops"
WORKDIR $HOME/app
