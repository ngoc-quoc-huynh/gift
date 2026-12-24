.PHONY: check-code check-files style test launcher-icon splash-screen

check-code:
	dart run dart_code_linter:metrics check-unused-code lib

check-files:
	dart run dart_code_linter:metrics check-unused-files lib

style:
	dart format lib test
	flutter analyze
	dart run dart_code_linter:metrics analyze lib test --set-exit-on-violation-level=warning

test:
	flutter test --test-randomize-ordering-seed=$(or $(seed),random)

launcher-icon:
	dart run flutter_launcher_icons --file launcher_icon.yaml

splash-screen:
	dart run flutter_native_splash:create --path=splash_screen.yaml
