.PHONY: launcher-icon splash-screen

include ../../../tool/flutter.mk

launcher-icon:
	dart run flutter_launcher_icons --file launcher_icon.yaml

splash-screen:
	dart run flutter_native_splash:create --path=splash_screen.yaml
