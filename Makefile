IMAGE_TAG := $(IMAGE_TAG)
IMAGE := mobiledevops/vega-sdk-image
CHROME ?= /Applications/Google Chrome.app/Contents/MacOS/Google Chrome

# The Vega SDK exists for x86_64 only
release:
	docker buildx build --platform linux/amd64 \
		-t $(IMAGE):latest -t $(IMAGE):$(IMAGE_TAG) --push .

build:
	docker build --platform linux/amd64 --load -t $(IMAGE) .

lint:
	shellcheck bin/vega-build test/run.sh

test: build
	docker run --rm --platform linux/amd64 -v "$(CURDIR)/test:/src:ro" $(IMAGE) bash /src/run.sh

run:
	docker run -it --rm --platform linux/amd64 $(IMAGE) /bin/bash

social-preview:
	"$(CHROME)" --headless=new --hide-scrollbars --window-size=1280,640 --virtual-time-budget=5000 \
		--screenshot="$(CURDIR)/docs/images/social-preview.png" "file://$(CURDIR)/docs/images/social-preview.html"

.PHONY: release build lint test run social-preview
