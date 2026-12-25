TOOL_DIR := $(dir $(lastword $(MAKEFILE_LIST)))

ifeq ($(I18N),true)
.PHONY: i18n check-i18n

i18n:
	dart run slang

check-i18n:
	dart run slang analyze
endif

.PHONY: check-code check-files style test coverage

check-code:
	dart run dart_code_linter:metrics check-unused-code lib

check-files:
	dart run dart_code_linter:metrics check-unused-files lib

style:
	dart format lib test
	flutter analyze $(ANALYZE_PATHS)
	dart run dart_code_linter:metrics analyze lib test --set-exit-on-violation-level=warning

ifeq ($(BUNDLE_TESTS),true)
.PHONY: _bundle-tests
TEST_DIR := .dart_tool/test_bundles
TEST_SETUP := _bundle-tests

_bundle-tests:
	dart $(TOOL_DIR)bundle_tests.dart
endif

TEST_COMMAND = flutter test $(TEST_DIR) $(TEST_FLAGS) --test-randomize-ordering-seed=$(or $(seed),random)

test: $(TEST_SETUP)
	$(TEST_COMMAND)

coverage: $(TEST_SETUP)
	@command -v lcov >/dev/null || \
		{ echo "Install LCOV with brew install lcov or sudo apt-get install lcov." >&2; exit 1; }
	$(TEST_COMMAND) --coverage
	@lcov --no-function-coverage --ignore-errors unused,unused \
		--exclude '*.g.dart' --exclude 'lib/injector.dart' \
		--list coverage/lcov.info
