NAME = SwiftReachability
CONFIG = debug

GENERIC_PLATFORM_IOS = generic/platform=iOS
GENERIC_PLATFORM_MACOS = platform=macOS
GENERIC_PLATFORM_MAC_CATALYST = platform=macOS,variant=Mac Catalyst
GENERIC_PLATFORM_TVOS = generic/platform=tvOS
GENERIC_PLATFORM_WATCHOS = generic/platform=watchOS
GENERIC_PLATFORM_VISIONOS = generic/platform=visionOS

SIM_PLATFORM_IOS = platform=iOS Simulator,id=$(call udid_for,iOS Simulator,^iPhone [0-9]+ Pro)
SIM_PLATFORM_MACOS = platform=macOS
SIM_PLATFORM_MAC_CATALYST = platform=macOS,variant=Mac Catalyst
SIM_PLATFORM_TVOS = platform=tvOS Simulator,id=$(call udid_for,tvOS Simulator,TV)
SIM_PLATFORM_WATCHOS = platform=watchOS Simulator,id=$(call udid_for,watchOS Simulator,Watch)
SIM_PLATFORM_VISIONOS = platform=visionOS Simulator,id=$(call udid_for,visionOS Simulator,Vision)

GREEN='\033[0;32m'
NC='\033[0m'

build-all-platforms:
	for platform in \
	  "$(GENERIC_PLATFORM_IOS)" \
	  "$(GENERIC_PLATFORM_MACOS)" \
	  "$(GENERIC_PLATFORM_MAC_CATALYST)" \
	  "$(GENERIC_PLATFORM_TVOS)" \
	  "$(GENERIC_PLATFORM_WATCHOS)" \
	  "$(GENERIC_PLATFORM_VISIONOS)"; \
	do \
		echo -e "\n${GREEN}Building $$platform ${NC}"\n; \
		set -o pipefail && xcrun xcodebuild build \
			-workspace $(NAME).xcworkspace \
			-scheme $(NAME) \
			-configuration $(CONFIG) \
			-destination "$$platform" | xcpretty || exit 1; \
	done;

test-all-platforms:
	for platform in \
	  "$(SIM_PLATFORM_IOS)" \
	  "$(SIM_PLATFORM_MACOS)" \
	  "$(SIM_PLATFORM_MAC_CATALYST)" \
	  "$(SIM_PLATFORM_TVOS)" \
	  "$(SIM_PLATFORM_WATCHOS)" \
	  "$(SIM_PLATFORM_VISIONOS)"; \
	do \
		echo -e "\n${GREEN}Testing $$platform ${NC}\n"; \
		set -o pipefail && xcrun xcodebuild test \
			-workspace $(NAME).xcworkspace \
			-scheme $(NAME) \
			-configuration $(CONFIG) \
			-destination "$$platform" | xcpretty || exit 1; \
	done;

lint:
	swiftlint lint --strict

.PHONY: build-all-platforms test-all-platforms lint

# Picks a simulator from the destinations xcodebuild accepts for the scheme, so devices with broken or
# unsupported runtimes are never used. Prefers names matching $(2), then the newest OS, then the highest name.
define udid_for
$(shell xcrun xcodebuild -showdestinations -workspace $(NAME).xcworkspace -scheme $(NAME) 2>/dev/null | \
	awk -v platform='$(1)' -v pattern='$(2)' ' \
		index($$0, "platform:" platform ",") && /OS:/ { \
			line = $$0; sub(/.*id:/, "", line); id = line; sub(/,.*/, "", id); \
			os = line; sub(/.*OS:/, "", os); sub(/,.*/, "", os); \
			name = line; sub(/.*name:/, "", name); sub(/ }$$/, "", name); \
			split(os, v, "."); version = v[1] * 10000 + v[2] * 100 + v[3]; \
			tier = (name ~ pattern) ? 1 : 0; \
			if (!found || tier > bestTier || (tier == bestTier && (version > bestVersion || \
				(version == bestVersion && name > bestName)))) { \
				found = 1; bestTier = tier; bestVersion = version; bestName = name; bestId = id; \
			} \
		} \
		END { if (found) print bestId }')
endef
