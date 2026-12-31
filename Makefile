.DEFAULT_GOAL := help

# Resolve Flutter binary: respect explicit FLUTTER override, otherwise PATH,
# otherwise the local macOS SDK installation path.
DEFAULT_LOCAL_FLUTTER := /Users/seanrafferty/Documents/sdks/flutter/bin/flutter
FLUTTER ?= $(shell if command -v flutter >/dev/null 2>&1; then command -v flutter; elif [ -x "$(DEFAULT_LOCAL_FLUTTER)" ]; then printf '%s' "$(DEFAULT_LOCAL_FLUTTER)"; else printf 'flutter'; fi)

# Resolve JDK 21 if installed (avoids issues when Android Studio bundles a newer JDK).
JDK_DIR ?= $(shell for d in /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home /usr/local/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home; do if [ -d "$$d" ]; then printf '%s' "$$d"; break; fi; done)
ifneq ($(strip $(JDK_DIR)),)
export JAVA_HOME := $(JDK_DIR)
export PATH := $(JDK_DIR)/bin:$(PATH)
endif

APP_DIR := app
APK_DIR := $(APP_DIR)/build/app/outputs/flutter-apk

BUILD_MODE ?= release
DEVICE_ID ?=
DEVICE_FLAG := $(if $(DEVICE_ID), -d "$(DEVICE_ID)",)

.PHONY: \
	help \
	validate-build-mode \
	pub-get \
	analyze \
	test \
	ci \
	android-apk \
	android-build \
	android-run \
	android-install

help:
	@echo "NZ Travel Flutter Makefile"
	@echo ""
	@echo "Flutter Targets:"
	@echo "  make pub-get          Install Flutter dependencies"
	@echo "  make analyze          Run static analysis"
	@echo "  make test             Run unit & widget tests"
	@echo "  make ci               Run pub-get, analyze, and test"
	@echo ""
	@echo "Android Targets:"
	@echo "  make android-apk      Build APK and copy to $(APK_DIR)/nz-travel-<mode>.apk"
	@echo "  make android-build    Run ci checks and build Android APK"
	@echo "  make android-run      Run Android app on a connected device/emulator"
	@echo "  make android-install  Build APK and install onto a connected Android device"
	@echo ""
	@echo "Variables:"
	@echo "  BUILD_MODE=$(BUILD_MODE)  (release | debug)"
	@echo "  DEVICE_ID=$(DEVICE_ID)          (optional Flutter/ADB device ID)"
	@echo "  FLUTTER=$(FLUTTER)"
	@echo "  JDK_DIR=$(JDK_DIR)"
	@echo ""
	@echo "Examples:"
	@echo "  make android-apk"
	@echo "  make android-build BUILD_MODE=release"
	@echo "  make android-install DEVICE_ID=emulator-5554"

validate-build-mode:
	$(if $(filter-out release debug,$(BUILD_MODE)),$(error Invalid BUILD_MODE='$(BUILD_MODE)'. Allowed values: release, debug))

pub-get:
	cd $(APP_DIR) && "$(FLUTTER)" pub get

analyze:
	cd $(APP_DIR) && "$(FLUTTER)" analyze

test:
	cd $(APP_DIR) && "$(FLUTTER)" test

ci: pub-get analyze test

android-apk: validate-build-mode
	cd $(APP_DIR) && "$(FLUTTER)" build apk --$(BUILD_MODE)
	cp "$(APK_DIR)/app-$(BUILD_MODE).apk" "$(APK_DIR)/nz-travel-$(BUILD_MODE).apk"
	@echo "Built APK: $(APK_DIR)/nz-travel-$(BUILD_MODE).apk"

android-build: validate-build-mode ci android-apk

android-run: validate-build-mode
	cd $(APP_DIR) && "$(FLUTTER)" run --$(BUILD_MODE)$(DEVICE_FLAG)

android-install: validate-build-mode android-apk
	cd $(APP_DIR) && "$(FLUTTER)" install --$(BUILD_MODE)$(DEVICE_FLAG)
