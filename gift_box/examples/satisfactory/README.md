# Gift Box

[![build status](https://github.com/ngoc-quoc-huynh/gift/actions/workflows/gift_box.yaml/badge.svg?branch=main)](https://github.com/ngoc-quoc-huynh/gift/actions/workflows/gift_box.yaml?query=branch%3Amain)
[![style](https://img.shields.io/badge/style-cosee__lints-brightgreen)](https://pub.dev/packages/cosee_lints)
[![license](https://img.shields.io/github/license/ngoc-quoc-huynh/gift)](https://raw.githubusercontent.com/ngoc-quoc-huynh/gift/refs/heads/main/LICENSE)

## Overview

Gift Box App is a Flutter application designed for birthday celebrants to receive and open their
digital gifts. Integrated with NFC Host Card Emulation (HCE), the app acts as a secure gift
receiver, waiting to be unlocked by a [Gift Key](../../../gift_keys).
When someone scans their phone using the Gift Keys App, the Gift Box App authenticates the incoming
**AID (Application Identifier)** and **password (PIN)**, unlocking the gift.

## Getting Started

### mise

We recommend [mise](https://mise.jdx.dev/installing-mise.html) to manage Flutter and Java.
Install mise, [activate it in your shell](https://mise.jdx.dev/shell-setup.html), and run
the following command from the repository root to install the required versions.

```bash
mise install
```

If you prefer a manual setup, install [Flutter](https://docs.flutter.dev/install/archive)
and [Eclipse Temurin](https://github.com/adoptium/temurin21-binaries/releases) at the versions
specified in [mise.lock](../../../mise.lock). Add both SDKs to your `PATH` and set `JAVA_HOME`
to the JDK home.

### Local development

1. Choose a gift box skin
    - In [config](lib/ui/resources/config.dart#1), set your preferred app skin.
    ```dart
    static const skin = Skin.red;
    ```
    - Update the launcher icon and splash screen with the following command:
   ```shell
   make skin color=red
   ```
2. Use own images in assets
   - If needed replace the images in [assets](assets/images) with your own images and update the
     corresponding paths in the [Assets](lib/ui/resources/assets.dart) class.
3. Configure the AID
    - Update the AID in [apduservice.xml](android/app/src/main/res/xml/apduservice.xml) to a custom
      one if needed
    - Set the AID in [config](lib/ui/resources/config.dart) to the one in the apduservice.xml
   ```dart
   static const aid = 'F0010203040506';
   ```
4. Set a PIN
    - Set a PIN in [config](lib/ui/resources/config.dart)
   ```dart
   static const pin = '1234';
   ```

### Code generation for translations

We are using [slang](https://pub.dev/packages/slang) to manage the translations.

Run the following command to generate the translations:

```bash
make i18n
```

## Code style

In our project, we follow a consistent code style to ensure readability, maintainability, and
collaboration among team members. Adhering to a unified code style not only improves code quality
but also enhances the overall development process.

To ensure adherence to our code style guidelines, we have developed custom lint rules and
metrics ([cosee_lints](https://pub.dev/packages/cosee_lints)).

To format and analyze the codebase, you can run the following command:

```sh
make style
```

### Code style enforcement with lefthook

To automatically format staged code before committing, we
use [lefthook](https://github.com/evilmartians/lefthook) as a pre-commit hook.
Our configuration ensures that only staged Dart files in the app directory are formatted with dart
format.

```sh
lefthook install
```

## Create a release APK

To generate a release APK for your application, follow the steps below:

1. Create a `key.properties` file in `android/.signing/`. Use the
   [`key.example.properties`](android/.signing/key.example.properties) file as a template:

   ```sh
   cp android/.signing/key.example.properties android/.signing/key.properties
   ```
2. Create a `keystore` file at `android/.signing/keystore.jks`:
   - **Option 1**: Using Android Studio

     You can generate a keystore directly from Android Studio by following
     the [official guide](https://developer.android.com/studio/publish/app-signing#generate-key).
   - **Option 2**: Using the Command Line

     Alternatively, use the `keytool` command to generate a keystore:
      ```sh
     make jks
      ```
     It asks for one password, so use it for both `storePassword` and `keyPassword`.
3. Create an environment on  [GitHub](https://github.com) with `gift_box` as name (optional, for
   GitHub Actions):
4. Set up secrets in GitHub (optional, for GitHub Actions):

   Next, you need to set up the following secrets in your GitHub repository:

   - **KEY_PASSWORD**: The password for the key.
   - **KEYSTORE_PASSWORD**: The password for the keystore.
   - **KEY_ALIAS**: The alias of the key, by default it is `gift_box`.
   - **KEYSTORE**: The base64-encoded version of your keystore file.

### Encoding the keystore file

1. Run the following command to encode your `android/.signing/keystore.jks` file:

   ```sh
   make encode-jks
   ```

2. Copy the content, and then paste it into the `KEYSTORE` secret on GitHub.

### Generate the release APK

Once your `keystore` and `key.properties` are set up, you can generate the release APK by running
the following command:

```sh
make apk
```

## Tests

```sh
make test                         # Run all tests in random order
make test seed=1                  # Repeat the order for seed 1
make coverage                     # Print line coverage
flutter test test/main_test.dart  # Run one test file
```

`make coverage` requires LCOV 2.x.
