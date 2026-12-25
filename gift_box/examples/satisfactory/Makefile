.PHONY: launcher-icon splash-screen skin apk jks encode-jks

I18N := true
BUNDLE_TESTS := true

include ../../../tool/flutter.mk

launcher-icon:
	@$(MAKE) check-color
	cp assets/skins/launcher_icon/android/$(color).png assets/launcher_icon/android.png
	cp assets/skins/launcher_icon/app/$(color).webp assets/images/launcher_icon.webp
	dart run flutter_launcher_icons --file launcher_icon.yaml

splash-screen:
	@$(MAKE) check-color
	cp assets/skins/splash_screen/android_12/$(color).png assets/splash_screen/android_12.png
	cp assets/skins/splash_screen/image/$(color).png assets/splash_screen/image.png
	dart run flutter_native_splash:create --path=splash_screen.yaml

skin:
	@$(MAKE) check-color
	@$(MAKE) launcher-icon
	@$(MAKE) splash-screen

check-color:
	@if ! echo "blue green purple red" | grep -wq "$(color)"; then \
        printf "Error: Please provide a correct color."; \
        printf "\nAllowed colors: blue, green, purple, red.\n\n"; \
        exit 1; \
    fi; \

apk:
	flutter build apk \
		--release \
		--obfuscate \
		--split-debug-info=./build/app/outputs/symbols \
		--target-platform android-arm64

jks:
	keytool -genkey -v -keystore android/.signing/keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias gift_box

encode-jks:
	base64 -i android/.signing/keystore.jks -w 0
