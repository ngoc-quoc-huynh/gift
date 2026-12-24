# Product

<!-- impeccable:product-schema 1 -->

Covers the `gift_box` package, its examples, and `gift_keys`.

## Platform

android

## Users

- **Giver:** the maintainer, who prepares gifts for people they know and saves the matching keys in Gift Keys.
- **Recipient:** has the gift box app, waits for the countdown to end, and then opens the gift.
- **Developers (secondary):** build their own gift box from the examples.

## Product Purpose

Give someone a digital gift that they look forward to and then open with a key on another phone.

## Capabilities and Constraints

Fixed in every gift box:

- The countdown comes first. The gift can only be reached once the time is up.
- The gift opens only when another phone presents the right key over NFC.
- During the countdown, the giver's photos fill the screen. Panels and effects stay subtle. The example photos are
  placeholders, so designs must work with any photo.
- The countdown and opening the gift need no account and no internet connection.

Birthdays are the main occasion. The `gift_box` package stays neutral, so an example can be for another one.

A key is an AID and a PIN. The Gift Keys app calls the PIN "password".

## Brand Commitments

Each example can have its own style and voice, and decides what follows the opened gift. The fixed rules under
Capabilities and Constraints apply to all of them.
