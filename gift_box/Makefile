.PHONY: check-code check-files style test

check-code:
	dart run dart_code_linter:metrics check-unused-code lib

check-files:
	dart run dart_code_linter:metrics check-unused-files lib

style:
	dart format lib test
	flutter analyze lib test
	dart run dart_code_linter:metrics analyze lib test --set-exit-on-violation-level=warning

test:
	flutter test --test-randomize-ordering-seed=$(or $(seed),random)
