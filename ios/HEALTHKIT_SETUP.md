# HealthKit Setup for Habit Tracker

This app syncs with [Apple HealthKit](https://developer.apple.com/documentation/healthkit/about-the-healthkit-framework) to read steps, water, and sleep data on iOS.

## Required: Enable HealthKit in Xcode

1. Open the iOS project in Xcode: from the project root, open the `ios` folder (e.g. **Open with Xcode** or `open ios/Runner.xcworkspace`).
2. Select the **Runner** target in the left sidebar.
3. Open the **Signing & Capabilities** tab.
4. Click **+ Capability** and add **HealthKit** (or **HealthKit iOS**).
5. Xcode will create or update the entitlements file with `com.apple.developer.healthkit`.

Without this step, HealthKit APIs will not work and you may see errors such as "Missing com.apple.developer.healthkit entitlement."

## Info.plist (already configured)

`Runner/Info.plist` already includes the required usage descriptions:

- **NSHealthShareUsageDescription** – used when the app requests **read** access to Health data (e.g. to show steps on the home page).
- **NSHealthUpdateUsageDescription** – used when the app requests **write** access (e.g. to record habit completion in Health).

See [Requesting authorization for HealthKit](https://developer.apple.com/documentation/healthkit/requesting_authorization_for_healthkit) and [Setting up HealthKit](https://developer.apple.com/documentation/healthkit/setting_up_healthkit) in Apple’s documentation.

## How the app uses HealthKit

- **Authorization**: The app requests read/write for Steps, Water, Sleep, and Distance (via the Flutter `health` package, which calls `HKHealthStore.requestAuthorization(toShare:read:)`).
- **Reading**: Today’s steps, water, and sleep are read using date-range queries (e.g. `HKStatisticsQuery` for step count, sample queries for water and sleep).
- **Privacy**: Only the data types listed above are requested; the user can allow or deny each in the system Health access sheet.

## References

- [About the HealthKit framework](https://developer.apple.com/documentation/healthkit/about-the-healthkit-framework)
- [Reading data from HealthKit](https://developer.apple.com/documentation/healthkit/reading_data_from_healthkit)
- [HealthKit Classes](https://developer.apple.com/documentation/healthkit/healthkit-classes)
