# Fieldnote Design Specification (v2)

Fieldnote is a modern, offline-first field utility for logging shop visits. The redesigned aesthetic pairs a crisp mineral-neutral canvas with elevated pure-white cards, a deep forest-obsidian hero summary card, refined typography, color-coded outcome chips, and a floating pill primary action—zero clipart, zero wireframe clutter, and high outdoor readability.

## Palette & Contrast

| Token | Hex | Role |
| --- | --- | --- |
| `canvas` | `#F4F5F6` | Cool mineral app background |
| `surface` | `#FFFFFF` | Elevated cards, inputs, back button |
| `surfaceMuted` | `#EEF0F2` | Subtle tonal fills and resting badges |
| `border` | `#E6E9EC` | Ultra-light hairline rings |
| `borderStrong` | `#CFD6DB` | Subtle dividers and unselected radio rings |
| `heroSurface` | `#111816` | Dark forest-obsidian hero summary card |
| `heroTrack` | `#24332E` | Progress track inside hero card |
| `heroBorder` | `#23302C` | Inner hairline divider inside hero card |
| `primary` | `#0F5C43` | Primary pill CTA, focus ring, selected border |
| `primaryPressed` | `#0B4633` | Pressed primary button |
| `primaryBright` | `#22C58B` | Live progress accent on dark hero surface |
| `primarySoft` | `#E7F5EE` | Selected outcome card & syncing notice tint |
| `textPrimary` | `#111816` | Display headings, shop names, primary values |
| `textSecondary` | `#55615C` | Supporting copy, notes, timestamps |
| `textHint` | `#74807B` | Input placeholder text |
| `syncedText` / `syncedSurface` / `syncedBorder` | `#0A6646` / `#E7F6EF` / `#BCE5D2` | Synced & all-caught-up state |
| `pendingAccent` / `pendingText` / `pendingSurface` / `pendingBorder` | `#E59500` / `#9A5B04` / `#FEF5E4` / `#F5DCAA` | Waiting/pending state |
| `failedAccent` / `failedText` / `failedSurface` / `failedBorder` | `#D92D20` / `#B42318` / `#FEF0EE` / `#F5C2BD` | Failed/storage-error state |

## Layout, Typography & Elevation

- **Bundled Roboto sans-serif** with tight display tracking (`-1.0` on headings) and `FontFeature.tabularFigures()` on counts and timestamps.
- **4px spacing rhythm**, `20–24px` card radii, `16px` control/input radii, `999px` full-pill CTAs and status badges.
- **Layered elevation:** soft ambient shadows (`blurRadius: 16–24`, low opacity) paired with `1px` hairline rings.
- **48dp+ touch targets** on every interactive control (`56dp` floating pill primary buttons).
- **Responsive:** single-column mobile flow, centered at `maxWidth: 640`; metric rows and outcome grids collapse cleanly on narrow widths or large text scaling.
- **Reduced motion:** transitions drop to `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is enabled.

## Screens

### Today's Visits (`TodaysVisitsScreen`)

- **Header:** rounded-squircle emerald `FieldnoteLogoMark` + bold wordmark + subtle white date pill (`Mon, Dec 21`); below it, `Today's Visits` (`32px`) and `Your visits, even offline.`
- **Hero Summary Card (`DailyTotalsStrip`):** deep forest-obsidian (`#111816`) card showing `Total`, `Synced`, and `Outstanding` counts with tabular numerals and a live emerald sync progress bar.
- **Sync Status Strip (`SyncStatusPanel`):** compact tinted surface explaining `Visits are saved on this device first.` with a crisp pill action button (`Retry all` / `Sync now`) when applicable.
- **Visits List / Empty State:**
  - Empty: refined concentric tonal icon badge (`FieldnoteEmptyIllustration`), `No visits logged yet`, `Start your day by recording your first shop visit.`
  - Populated: elevated white `VisitCard`s with shop name, timestamp, color-coded outcome chip, note preview, status pill (`Pending`, `Syncing`, `Synced`, `Failed`), inline soft-rose error inset, and pill `Retry` button when failed.
- **Floating Bottom Action:** full-width pill `Log a Visit` button hovering over a soft canvas gradient.

### Log a Visit (`LogVisitScreen`)

- **Header:** circular elevated white back button, `Log a Visit`, `Record the details of your shop visit.`
- **Form:** required `Shop name`, tactile `OutcomeSelector` cards with color-coded icon tiles and check indicators, optional multiline `Note`, and inline error banner if local save throws.
- **Floating Bottom Action:** full-width pill `Save Visit` button.
