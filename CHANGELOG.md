# Changelog

## [1.1.0]

### Breaking

- `INSTALL_DENGAGE_GEOFENCE` and the `after_prepare` hook are removed. Geofence is now a separate plugin: remove the preference from `config.xml` and run `cordova plugin add <path-to-this-repo>/geofence`

### Updates

- Android Dengage SDK `6.0.95` -> `6.0.106`, `firebase-messaging` `23.3.1` -> `23.4.1`
- iOS Dengage SDK git branch `version/5.100` -> tag `5.109`
- CocoaPods specs now come from the CDN instead of cloning the multi-GB `CocoaPods/Specs` git repository
- The Android SDK version is declared only in `plugin.xml`, so overriding `ANDROID_DENGAGE_SDK` now works
- New optional `cordova-plugin-dengage-hms` (`hms/` folder) for Huawei push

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
