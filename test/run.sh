#!/bin/bash
# Runs inside the image: checks the tools, creates new Vega sample projects and builds them
# with vega-build.
set -euo pipefail

uname -m
node --version
npm --version
yarn --version
pnpm --version
vega --version
vega --version | grep "Active SDK Version: $VEGA_SDK_VERSION"
vega sdk list-installed

# The Vega Virtual Device is not part of the image
if [ -d "$KEPLER_SDK_PATH/vvd/images" ]; then
  echo "The image contains the Vega Virtual Device" >&2
  exit 1
fi

# A new React Native app, the same way as in the README
cd "$HOME/app"
vega project generate --template helloWorld --name Sample --packageId net.mobiledevops.sample --outputDir sample
cd sample
vega-build 2>&1 | tee /tmp/build.log
for arch in x86_64 armv7 aarch64; do
  test -s "build/$arch-release/sample_$arch.vpkg"
done

# The package has to contain the JavaScript bundle
mkdir /tmp/vpkg
tar --zstd -xf build/aarch64-release/sample_aarch64.vpkg -C /tmp/vpkg
test -s /tmp/vpkg/bundle/index.hermes.bundle

# Debug build without installing the dependencies again
vega-build --debug --skip-install
test -s build/x86_64-debug/sample_x86_64.vpkg

# Wrong input has to fail with a clear message
cd "$HOME/app"
if vega-build > /tmp/wrong.log 2>&1; then
  echo "vega-build accepted a folder without package.json" >&2
  exit 1
fi
grep "No package.json" /tmp/wrong.log
echo "Sample app built successfully"
