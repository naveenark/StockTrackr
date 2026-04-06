# StockTrackr Makefile

.PHONY: setup project clean-project format-fix lint-fix formatter install-hooks help

# make setup
setup:
	./tools/scripts/setup.sh
	@$(MAKE) install-hooks

# make project
project:
	./tools/scripts/gen-project.sh
ifdef CI
	xcodebuild -resolvePackageDependencies -derivedDataPath DerivedData
else
	xcodebuild -resolvePackageDependencies
endif

# make clean-project
clean-project:
	@DERIVED_DATA=$$(xcodebuild -showBuildSettings 2>/dev/null | grep -m1 -i deriveddatapath | awk -F' = ' '{print $$2}'); \
	if [ -z "$$DERIVED_DATA" ]; then DERIVED_DATA=~/Library/Developer/Xcode/DerivedData; fi; \
	rm -rf "$$DERIVED_DATA"; \
	rm -rf StockTrackr.xcodeproj; \
	rm -rf .xcodegen; \
	echo "🚀 Regenerating project..."; \
	./tools/scripts/gen-project.sh -f
ifdef CI
	xcodebuild -resolvePackageDependencies -derivedDataPath DerivedData
else
	xcodebuild -resolvePackageDependencies
endif

# make open
open: project
	@open StockTrackr.xcodeproj

# Run SwiftFormat to auto-format code
format-fix:
	mint run nicklockwood/SwiftFormat . --swiftversion 6.0

# Run SwiftLint with auto-correction
lint-fix:
	mint run realm/SwiftLint --fix

# Run both SwiftFormat and SwiftLint autocorrect
formatter:
	@echo "🔧 Formatting all files..."
	@$(MAKE) format-fix
	@echo "✨ Running SwiftLint..."
	@$(MAKE) lint-fix

# Analyze dead code with Periphery
analyze:
	@echo "🔍 Analyzing for unused code..."
	mint run periphery scan

# make install-hooks
install-hooks:
	@echo "📦 Installing Git hooks..."
	@./tools/scripts/install-git-hooks.sh

# make build
build: project
	@echo "🔨 Building project..."
	@xcodebuild -project StockTrackr.xcodeproj \
		-scheme StockTrackr \
		-destination 'platform=iOS Simulator,name=iPhone 16' \
		-configuration Debug \
		build

# make test
test: project
	@echo "🧪 Running tests..."
	@xcodebuild -project StockTrackr.xcodeproj \
		-scheme StockTrackr \
		-destination 'platform=iOS Simulator,name=iPhone 16' \
		-configuration Debug \
		test

# make clean
clean:
	@echo "🧹 Cleaning..."
	@rm -rf StockTrackr.xcodeproj
	@rm -rf .xcodegen
	@rm -rf DerivedData
	@rm -rf ~/Library/Developer/Xcode/DerivedData/StockTrackr-*
	@echo "✅ Clean complete!"

# make help
help:
	@echo "StockTrackr - Available Commands"
	@echo ""
	@echo "  setup          Install dependencies (Homebrew, Mint, tools)"
	@echo "  project        Generate Xcode project from project.yml"
	@echo "  open           Generate and open project in Xcode"
	@echo "  clean-project  Clean and regenerate project"
	@echo "  build          Build the project"
	@echo "  test           Run unit tests"
	@echo "  formatter      Run SwiftFormat and SwiftLint"
	@echo "  format-fix     Run SwiftFormat only"
	@echo "  lint-fix       Run SwiftLint with autocorrect"
	@echo "  analyze        Run Periphery to find unused code"
	@echo "  install-hooks  Install Git hooks"
	@echo "  clean          Remove generated files"
	@echo ""
	@echo "Quick Start:"
	@echo "  1. make setup    # Install dependencies"
	@echo "  2. make open     # Generate & open in Xcode"
