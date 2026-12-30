# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Emulator mode (`--dart-define=USE_FIREBASE_EMULATOR=true`) that runs the
  app against the local Firebase Emulator Suite.
- `tool/seed`: seeds the emulators with a demo rider, three Jaipur shops and
  a realistic mix of orders.
- `tool/screenshots`: Playwright script that captures the README screenshots
  at 2x in light, dark and desktop layouts.
- Docker image with the web app and seeded emulators, published to GHCR.
- CI, release-on-tag, GitHub Pages and container workflows; Dependabot.
- Code of conduct, security policy and this changelog.
- Riders can join a shop with the code it gives them, or accept an invitation
  sent to their confirmed email address. They then see that shop's orders
  without waiting for platform approval. Profile lists their shops. Needs the
  `respondToShopInvite` function and rules from the admin panel repository.

### Changed
- `google_fonts` upgraded to 6.3, so the app builds with Flutter 3.50.

### Already in the app before this changelog started
- Multi-store delivery partner app: sign-in, rider onboarding, going online
  with location sharing, nearby deliveries, server-checked acceptance,
  step-by-step order status, maps hand-off, earnings, profile and dark mode.
