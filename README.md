# Telegram Expressive

An unofficial Windows x64 fork of Telegram Desktop 7.5.3, with a native Qt refresh inspired by Material 3 Expressive and Nexus Clipboard.

[فارسی](README.fa.md) · [Windows x64 CI](../../actions/workflows/windows-x64.yml) · [Upstream documentation](README.upstream.md)

## What changed

- Rounded native surfaces for chat selection and search, message composition, menus and the window shell.
- Tonal Mint light and dark palettes across settings, profile, media, dialogs, onboarding and Premium.
- Input direction and geometry refinements, including right-to-left calendar selection.

Messaging and authentication remain upstream. Not every individual surface has been redesigned or exercised in a full client.

## Windows developer builds

CI uses the upstream Windows toolchain and SDK. The custom `lib_ui` changes are maintained as a patch against the pinned upstream submodule and applied before building. The workflow builds Telegram, Updater and the x64 widget helper, verifies PE architecture and uploads checksums. Its separate startup check runs in a fresh blocked-network profile. It does not sign in or test messaging.

Artifacts are **unsigned test-API builds**, not an official Telegram distribution. Do not replace your daily Telegram installation or use an existing Telegram profile with a test build. No Windows startup or build result is claimed until the corresponding workflow step succeeds.

- [Upstream build requirements](docs/building-win.md)
- [License and notices](LICENSE) · [Upstream authors and OpenSSL exception](LEGAL)
