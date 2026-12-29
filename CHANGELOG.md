# Changelog

## [1.1.0]

### Updates

- Android Dengage SDK `6.0.95` -> `6.0.107`, `firebase-messaging` `23.3.1` -> `23.4.1`
- Works with `cordova-ios` 8 (and 7); the `cordova-plugin-add-swift-support` dependency is removed
- iOS Dengage SDK git branch `version/5.100` -> tag `5.109`
- CocoaPods specs now come from the CDN instead of cloning the multi-GB `CocoaPods/Specs` git repository
- The Android SDK version is declared only in `plugin.xml`, so overriding `ANDROID_DENGAGE_SDK` now works
- Huawei push is optional: set `INSTALL_DENGAGE_HMS` to `true` in `config.xml`
- `INSTALL_DENGAGE_GEOFENCE` now also works on iOS with `cordova prepare` for all platforms, and runs `pod install` itself

### Fixes

- Android `getInboxMessages(offset, limit)` passed the two values to the native SDK in the wrong order
- iOS no longer crashes when a payload is passed as a JSON string or an argument has an unexpected type
- iOS answers `onMessageReceived` and `setFirebaseIntegrationKey` with an error instead of never calling back
- README: the iOS push URL key is `DengageApiUrl`, not `DengagePushApiUrl`
- New: `getInboxChannelMessages`, `sendInboxChannelEvents`, `removeInAppMessageDisplay`, `setLocationPermission`

## [1.0.27] - 2026-07-27

### Updates

- Bump Android Dengage SDK from `6.0.92` to `6.0.95`
- Bump iOS Dengage SDK from CocoaPods `~> 5.96` to git branch `version/5.100` (same source as React Native)
- Document bundled native SDK versions in README
- `INSTALL_DENGAGE_GEOFENCE` defaults to **`false`** on Android and iOS (opt-in via `config.xml`); iOS no longer always installs the `DengageGeofence` pod

## [1.0.26] - 2026-06-12

### Updates

- Bump Android Dengage SDK to `6.0.92`
- Bump iOS Dengage SDK CocoaPods spec to `~> 5.96`
