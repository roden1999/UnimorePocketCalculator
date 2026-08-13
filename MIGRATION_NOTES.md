# Blazor-to-Flutter migration

## Preserved behavior

- Basic arithmetic calculator
- Coil weight, material weight, length, width, and thickness formulas
- Commercial length and commercial weight helpers
- Currency conversion with 30-day history from Frankfurter
- Age calculator
- Complete gauge 3–38 reference table with a fixed header while scrolling
- Single Aquas and Dos Aguas roof-length calculator
- Existing UPC branding and source artwork

## 1.1.0 interface refresh

- Redesigned the home page, navigation drawer, calculator menu, and every calculator screen with one responsive Material 3 visual system.
- Redesigned the basic calculator keypad and display for short and tall Android screens.
- Redesigned currency conversion around live editable amounts, swapping, refresh state, and a 30-day chart.
- Added matching transparent Currency and Age illustrations generated specifically for the existing UPC icon family.
- Enabled edge-to-edge Android rendering and kept system bars readable.
- Drawer and home footer now show version `1.1.0`; copyright is fixed to 2021.

## 1.2.0 productivity expansion

- Persistent calculation history with project names, delete/undo, copy, and sharing.
- Favorite calculators, recent tools, Calculator Menu search, and responsive tablet layouts.
- Metric/imperial conversion that preserves entered measurements when switching systems.
- Carbon steel, stainless, aluminum, copper, brass, galvanized steel, and custom densities.
- Profile weights for sheet/flat bar, round bar, square bar, pipe/tube, angle bar, and channel.
- Gauge rows can send their thickness directly to compatible metal calculators.
- Roof takeoff now includes pitch, slope, roof area, overlap, waste, panel count, and weight.
- Quotation builder includes materials, labor, delivery, markup, tax, history, PDF, and PNG sharing.
- Currency rates are cached locally for offline conversion with last-updated status.
- Dark mode and English/Filipino interface preferences are stored locally.
- Version `1.2.0` uses Play Store version code `5` and continues to target API 36.

## 1.2.1 roof restoration

- Restored the original roof calculator as the default mode with Height `a`, Base `b`, Hypotenuse `c`, and the original residential/warehouse allowance note.
- Added precise Single Aguas and Dos Aguas A/B/C formula diagrams beside the calculated result.
- Preserved the expanded roof material takeoff as a separate optional mode.
- Version `1.2.1` uses Play Store version code `6` and continues to target API 36.

## Play Store continuity

- Android application ID: `com.unimore.unimorepocketcalculator`
- Previous release: `1.0.2` (version code `3`)
- Previous Flutter release: `1.1.0` (version code `4`)
- Previous Flutter release: `1.2.0` (version code `5`)
- Current Flutter release: `1.2.1` (version code `6`)
- Minimum Android SDK: API 24
- Target/compile Android SDK: API 36
- Release signing uses the unchanged legacy upload keystore through environment variables.

Set `UPC_STORE_PASSWORD` and `UPC_KEY_PASSWORD` in the current environment, then run `tool\build_play_store.ps1` after Flutter is on `PATH` to create the signed bundle. Keystores and passwords are intentionally excluded from Git.

## Important release checks

1. Upload `build\app\outputs\bundle\release\app-release.aab` to an internal testing track first.
2. Confirm Play Console accepts the signing certificate and version code.
3. Test upgrade installation over the currently published app; app data should remain intact because the package ID and signer are unchanged.
4. Complete the Data safety form accurately: the currency tool contacts `api.frankfurter.app`; calculation history, project names, preferences, and quotations are stored only on the user's device unless the user explicitly shares an export.
5. Promote the tested release through closed/open testing or production in Play Console.

## Emulator verification

Tested on a Pixel 6 emulator running Android 14/API 34. Verified cold launch, navigation, calculator menu, arithmetic precedence (`2 + 3 × 4 = 14`), coil weight (`1000/500/1200 mm = 5,548.84 kg`), live USD/EUR conversion and trend chart, and the gauge reference table. No Flutter or Android runtime crashes were recorded. Emulator testing also identified and fixed a clipped final keypad row on the basic calculator.
