# Changelog

## Unreleased

- Added optional festive December accents to the native menu dashboard, enabled by default and removable in Settings without changing alarm behavior.
- Extended the December style to warning overlays with a frosty blue glow, drifting cold mist and snowflakes, heavier ice crystals, and animated perimeter lights while keeping critical wording clear.
- Added selectable synthesized Warm Chime and Winter Bells sounds without removing or changing the existing Battery Panic Siren.
- Added a separate ascending confirmation chime and green completion overlay for charging reminders, including explicit fully charged copy at 100%.
- Added a modern protection overview so low-battery, charging-reminder, and sound settings are visible at a glance.
- Reworked the menu battery-history area into a modern rounded card with clearer hierarchy, range selection, and chart affordance.
- Capped all alarm snoozes at the documented 30-minute safety limit, even when malformed or oversized durations are supplied internally.
- Updated the vendored, checksum-verified Sparkle framework from 2.9.5 to 2.10.1 while preserving the existing EdDSA trust root.
- Improved the GitHub action in Settings so it opens the Battery Panic repository directly.

## 0.7.0

- Added quiet launch and reopen update probes that present Sparkle only when a newer release exists, while preserving the manual update action.
- Added responsive Sparkle release notes with a clear summary, categorized changes, and an accessible scroll cue.
- Reworked the range selector into an underlined inline control that resets to Last 30 min whenever the menu opens.
- Refined the chart with a left-to-right reveal, stronger grid, integrated hover-only axes, supported per-range forecasts, and genuine charging markers.
- Kept hover points on real render measurements and reduced boundary chatter without interpolating tooltip values.
- Added honest neutral gaps in day and week views when no observations were recorded while the Mac was unavailable.
- Optically centered symbols and text in the native menu action rows.

## 0.6.0

- Replaced the compact menu summary with a native battery dashboard that shows real percentage, power state, remaining time, health, and alarm state.
- Added private local battery history with selectable 30-minute, one-hour, one-day, and one-week views.
- Added a smooth, dynamically scaled history chart with exact hover values, robust average drain, short forecasts, and true charging-only green segments.
- Added a red percentage-only menu bar pulse while a low-battery alarm is paused, including a static Reduce Motion state and automatic cleanup when the pause or alarm condition ends.
- Removed visible keyboard shortcuts from menu actions and aligned every native SF Symbol action row.
- Removed the unused WidgetKit extension, app-group plumbing, and fake fallback status while retaining the menu bar app, alarms, overlays, sounds, and Sparkle updates.
- Hardened battery monitoring, optional IOKit metadata, settings values, onboarding, launch-at-login truth, and accessibility behavior.
- Updated Sparkle to 2.9.5 and expanded native regression, persistence, rendering, packaging, and provenance checks.

## 0.5.16

- Restored stable vertical baselines for the mode label, warning title, and subtitle in every full-screen alarm overlay.
- Fixed the crowded title area and oversized subtitle gap visible in normal alarms, previews, critical mode, and charging reminders.
- Added adaptive title and subtitle sizing so compact displays keep the complete warning inside the card.
- Kept per-frame surface clearing from 0.5.15, so animated overlays remain free of duplicated or smeared text.
- Added pixel-band spacing regression checks for all five alarm variants at 1920x1080 and 1280x800.

## 0.5.15

- Prevented charging reminders from appearing immediately after app launch or login when the battery is already at or above the configured threshold.
- Charging reminders now require the battery to cross the threshold during the current charging session.
- Cleared the transparent overlay surface before every animation frame to prevent duplicated or distorted text.
- Separated and aligned text regions for normal alarms, previews, critical battery mode, and charging reminders.
- Added startup-session policy coverage and pixel-level overlay rendering regression tests.

## 0.5.14

- Rebuilt the menu bar battery icon with uniform Retina-safe geometry so it no longer looks stretched.
- Made the battery fill accurately represent 0% through 100%, including a truly empty state and a clean full state.
- Kept one clear charging indicator in the status bar while adding a geometric charging bolt to the larger menu header icon.
- Added automated geometry and raster tests for empty, full, charging, and scaled icon states.
- Updated the bundled Sparkle framework from 2.9.3 to 2.9.4.
- Enabled secure automatic background downloads and installation when macOS permissions allow it.
- Moved the launch update check onto Sparkle's recommended startup lifecycle and added privacy-safe error logging.
- Explicitly disabled Sparkle system profiling.

## 0.5.13

- Fixed the red overlay card text alignment so battery percentages no longer crowd or overlap the battery icon.
- Tuned the warning title size and text spacing for preview and real low-battery alarms.

## 0.5.12

- Improved the menu bar and menu header battery icon rendering so the battery shape looks less squeezed.
- Enlarged the first-launch welcome setup tiles for better spacing and readability.
- Fixed Settings opening at the previous scroll position; it now starts at the top when opened.
- Reworked the Sparkle release notes page used by Version History.
- Increased the styled DMG staging size so release DMG packaging completes reliably.

## 0.5.11

- Added a charging reminder that appears once per charging session when the Mac reaches the configured charging percentage.
- Added charging reminder settings with an enabled toggle and an adjustable 50% to 100% threshold, defaulting to 80%.
- Added automatic critical battery mode at 2% or below with stronger red overlay wording and pulse intensity.
- Added logic tests for charging reminders, session reset behavior, and critical low-battery mode.
- Updated README, release notes, appcast, and release package versions.

## 0.4.0

- Reworked the app and menu bar icon so the critical state is cleaner and no longer uses a squeezed exclamation mark.
- Fixed Battery Panic Siren playback by matching the generated audio buffer to the Mac output format.
- Added repeated playback for Apple system warning sounds while a real low-battery alarm remains active.
- Made all red-screen previews a fixed short 4-second test.
- Improved the first-run welcome screen with more spacing and a personal note from Leon.
- Reduced overlay drawing work to keep the pulsing warning smoother over time.
- Updated README previews, release notes, and local app bundle version.

## 0.3.0

- Redesigned the red warning overlay copy and layout to feel more distinct and ownable.
- Added a built-in synthesized Battery Panic Siren sound.
- Added live pulsing overlay preview inside Settings.
- Improved the menu bar dropdown with a more readable status/settings summary.
- Removed the duplicate creator link from the top menu header while keeping credits lower in the menu.

## 0.2.0

- Added adjustable pulse speed and pulse intensity settings.
- Added selectable macOS warning sounds and a Test Sound button.
- Added modern green, orange, red, and charging menu bar states.
- Added a richer menu bar dropdown with creator and GitHub links.
- Improved Settings spacing, sections, readability, and controls.
- Added README screenshot preview assets.
- Expanded README, SECURITY, CONTRIBUTING, and release documentation.
- Fixed the red overlay preview crash with a safer AppKit window initialization path.
- Ran a local security and secret scan before release prep.

## 0.1.0

- Initial Battery Panic app.
- Added menu bar app shell, battery monitoring, red pulsing overlay, settings window, warning sound, launch-at-login toggle, tests, and local app build script.
