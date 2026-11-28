NAME = SwiftReachability
CONFIG = debug

GENERIC_PLATFORM_IOS = generic/platform=iOS
GENERIC_PLATFORM_MACOS = platform=macOS
GENERIC_PLATFORM_MAC_CATALYST = platform=macOS,variant=Mac Catalyst
GENERIC_PLATFORM_TVOS = generic/platform=tvOS
GENERIC_PLATFORM_WATCHOS = generic/platform=watchOS
GENERIC_PLATFORM_VISIONOS = generic/platform=visionOS

SIM_PLATFORM_IOS = platform=iOS Simulator,id=$(call udid_for,iOS,iphonesimulator,^iPhone [0-9]+ Pro)
SIM_PLATFORM_MACOS = platform=macOS
SIM_PLATFORM_MAC_CATALYST = platform=macOS,variant=Mac Catalyst
SIM_PLATFORM_TVOS = platform=tvOS Simulator,id=$(call udid_for,tvOS,appletvsimulator,TV)
SIM_PLATFORM_WATCHOS = platform=watchOS Simulator,id=$(call udid_for,watchOS,watchsimulator,Watch)
SIM_PLATFORM_VISIONOS = platform=visionOS Simulator,id=$(call udid_for,xrOS,xrsimulator,Vision)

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
		case "$$platform" in *id=) echo "No available simulator found for $$platform"; exit 1;; esac; \
		set -o pipefail && xcrun xcodebuild test \
			-workspace $(NAME).xcworkspace \
			-scheme $(NAME) \
			-configuration $(CONFIG) \
			-destination "$$platform" | xcpretty || exit 1; \
	done;

lint:
	swiftlint lint --strict

.PHONY: build-all-platforms test-all-platforms lint

# Prints the UDID of a simulator for runtime platform $(1) (iOS, tvOS, watchOS, xrOS) and SDK $(2).
# Only runtimes that simctl reports as available and that the selected Xcode supports (not newer than
# its SDK) are used, so devices with broken runtimes are never picked. Prefers names matching $(3),
# then the newest OS, then the highest name.
define udid_for
$(shell jq -nr \
	--argjson runtimes "$$(xcrun simctl list runtimes available -j)" \
	--argjson devices "$$(xcrun simctl list devices available -j)" \
	--arg platform '$(1)' \
	--arg sdk "$$(xcrun --sdk $(2) --show-sdk-version)" \
	--arg pattern '$(3)' \
	'def version: split(".") | map(tonumber); \
	[ $$runtimes.runtimes[] \
		| select(.platform == $$platform and .isAvailable and (.version | version)[:2] <= ($$sdk | version)[:2]) \
		| . as $$runtime \
		| $$devices.devices[$$runtime.identifier][]? \
		| select(.isAvailable) \
		| { udid, rank: [(if (.name | test($$pattern)) then 1 else 0 end), ($$runtime.version | version), .name] } ] \
	| sort_by(.rank) | last | .udid // empty')
endef
