# Battery Panic 0.8.0 Release Notes

Battery Panic 0.8.0 adds a calm Christmas-season look, makes important protection settings easier to understand, and strengthens update and alarm safety.

## Highlights

### Optional Festive December Style

- A compact snowflake card appears in the menu dashboard during December.
- The seasonal card is enabled by default, can be disabled in Settings, and remains hidden outside December.
- Festive styling is local-only and never changes alarm thresholds, overlay colors, sounds, or update behavior.

### Clearer, More Modern Settings

- A new protection overview shows the low-battery threshold, charging reminder, and sound state at a glance.
- The new Appearance section explains exactly when seasonal styling is visible and what it does not change.
- The GitHub button now opens the Battery Panic repository directly.

### Safer and More Current

- Internal alarm snoozes are defensively capped at the documented 30-minute maximum.
- The checksum-verified updater framework is updated from Sparkle 2.9.5 to 2.10.1.
- The existing EdDSA update trust root is unchanged, and update checks still send no system profile.
- New native render tests cover both the dashboard and Settings window.

## Privacy

Battery history stays on the Mac, is retained for no more than seven days, and is never uploaded. The festive UI uses no network access, analytics, account, or tracking.

## Distribution Note

Battery Panic 0.8.0 is an Apple silicon (`arm64`) build for macOS 13 or later. It is locally/ad-hoc signed and is not Apple-notarized, so macOS may require approval in System Settings -> Privacy & Security on first launch. Sparkle separately verifies the EdDSA signature of update archives.
