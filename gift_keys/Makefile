.PHONY: launcher-icon splash-screen apk jks encode-jks

I18N := true
BUNDLE_TESTS := true

include ../tool/flutter.mk

launcher-icon:
	dart run flutter_launcher_icons --file launcher_icon.yaml

splash-screen:
	dart run flutter_native_splash:create --path=splash_screen.yaml

apk:
	flutter build apk \
		--release \
		--obfuscate \
		--split-debug-info=./build/app/outputs/symbols

jks:
	mkdir -p android/.signing
	keytool -genkey -v -keystore android/.signing/keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias gift_keys

encode-jks:
	base64 -i android/.signing/keystore.jks -w 0
