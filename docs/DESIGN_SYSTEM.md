# Crave — Design System Specification

## 1. Source of truth

The 57-screen HTML reference is the visual authority. The Flutter foundation is centralized in:

- `lib/core/theme/app_colors.dart`
- `lib/core/theme/app_typography.dart`
- `lib/core/theme/app_spacing.dart`
- `lib/core/theme/app_dimensions.dart`
- `lib/core/theme/app_radius.dart`
- `lib/core/theme/app_theme.dart`

Read the HTML for screen-specific composition and these Dart files for currently configured app tokens. Do not resolve discrepancies by inventing a third palette or style. Where source details cannot be represented by the global theme, document the local choice against the matching reference screen.

## 2. Visual character and palette

The design is a warm cookbook interface: cream paper backgrounds, deep brown text, clay-red primary actions, leaf-green supportive/success accents, turmeric highlights, white recipe cards, and peach-tinted supporting surfaces. A matching dark presentation uses deep brown-black backgrounds and warm cream text. The HTML also includes food illustration/photo colors that are content-specific, not general UI tokens.

Use `AppColors` for all shared color decisions. Current key values include:

| Role | Light | Dark |
|---|---|---|
| Background | `#FBF6EC` | `#1E1612` |
| Primary action/clay | `#A24A30` | `#E58563` |
| Main text | `#4A342B` | `#F3E9DC` |
| Muted text | `#64524A` | `#BCAEA2` |
| Secondary/leaf | `#5C7449` | `#A3B58E` |
| Accent/turmeric | `#E8B84A` | reference retains warm accents |
| Card surface | `#FFFFFF` | `#2A201A` |
| Supporting peach | `#F5E4D7` | `#3A2A22` |

The reference uses translucent overlays, dividers, glass-like controls, and state-dependent colors. Check the exact reference CSS and current ARGB constants before changing alpha or color values. Avoid duplicating identical colors under multiple names unless the semantic roles genuinely differ. Error/destructive red appears as `#B3261E`; do not use it as a general accent.

## 3. Typography

The HTML imports **Fraunces** (400, 600, italic 400), **DM Sans** (400, 500, 600), and **Caveat** (700). Fraunces is the display/heading/step face, DM Sans is the interface/body face, and Caveat appears for handwritten emphasis. The Dart styles define names and text scales, but no font binaries are currently bundled. Flutter does not retrieve CSS Google Font imports at runtime. Before claiming visual fidelity, source and bundle the correct licensed font files and declare the available weights/styles in `pubspec.yaml`; do not silently substitute a different font. Until then, family names can fall back to the platform font.

`AppTypography` defines the current type styles, including a 72 px display number, 56 px wordmark, 34 px screen title, 28/22/19 px display headings, 32 px cooking step, 20 px italic tagline, 17/16 px body and button text, and 14 px supporting labels. The HTML uses semibold (600) display headings, body weights 400–600, and the Caveat handwritten style at 700. Use text styles by semantic role; do not assign sizes ad hoc to match one screen if a named style fits.

The HTML body baseline uses 17 px with 1.35 line height. Headings use tighter explicit line heights; screen titles, recipe titles, and cooking step copy have their own hierarchy. Letter spacing is explicit on the wordmark (`-1.2 px`) and otherwise not broadly tracked.

## 4. Spacing and dimensions

`AppSpacing` and `AppDimensions` hold recurring values. The HTML canvas is 393 × 852; typical horizontal content padding is 20 px, with some navigation/button insets at 16 px. Recurring gaps include 4, 6, 8, 10, 12, 14, 16, 20, 24, and 30 px. This is an observed scale, not permission to force every layout onto a generic grid.

Common dimensions include a 54 px primary button, 50 px input, 44 px icon/touch target, 56 px row, 52 px top navigation bar, and 68 px bottom tab bar. Use these tokens when matching the corresponding component. Treat the HTML's 393 × 852 as a design comparison viewport, not a fixed production layout constraint.

## 5. Shape, borders, shadows, elevation

Current recurring radii are 10 px small, 16 px input/control, 24 px card, 27 px pill button, 30 px large panel, 38 px sheet, and 48 px device-frame reference. `AppRadius` contains reusable shapes. Pills/chips can be fully rounded as shown. Use the screen-specific HTML radius for image crops and nested panels.

The reference relies on subtle shadows rather than Material elevation: cards have soft brown shadows, primary buttons a clay-tinted shadow, floating glass controls a shallow shadow plus a faint inset edge, and scrims use translucency. `ThemeData` uses Material 3, but elevation defaults must not override the flatter, custom treatment in the HTML. The current global theme does not model every shadow variant as a separate token; if recurring Flutter components need them, add a focused shadow token file rather than embedding repeated shadow literals.

Borders are generally low-contrast warm brown with alpha; list separators are very subtle. Focus/error outlines are interaction states, not always-on card borders. Preserve visible keyboard focus and accessible contrast even when the static design uses a faint line.

## 6. Component rules

The implemented Welcome and Cookbook entry surfaces use existing theme tokens. Feature-local components include `CraveLogoMark`, `WelcomeBenefitRow`, `EmptyCookbookIllustration`, `EmptyCookbookActions`, `CookbookTabBar`, `AddRecipeSheet`, and `AddRecipeMethodRow`; none are cross-feature core components. The screen-specific CTA shadow uses the reference clay tint without adding a global token. The empty Cookbook illustration is custom painted from the geometry in Screen 32's inline SVG because no SVG package is present.

### Buttons

Primary actions use clay fill, cream/white text, semibold DM Sans, a 54 px minimum height, and rounded-pill ends. Secondary buttons use a quiet tinted/surface fill and no strong elevation. Destructive actions use semantic error treatment only where the design calls for destructive behavior. Preserve the large CTA placement and paired-action hierarchy shown in each screen. Keep adequate touch targets.

### Inputs

Inputs are warm tinted fills, generally 50 px high, 14 px horizontal padding, and 16 px radius. Placeholder/muted copy uses the muted text color. Focus/error states need clear outlines and readable validation. Larger pasted-text areas and structured ingredient fields should follow their corresponding screens rather than being forced to the compact field size.

### Cards and rows

Recipe cards use white/light or dark surface fill, 24 px outer radius in the primary pattern, with imagery clipped to smaller radii where shown. Rows are compact, align labels and trailing amounts, and use thin dividers when appropriate. Do not add a card border or elevation absent from the reference.

### Dialogs, sheets, and contextual controls

Bottom sheets rise from the bottom with a large rounded top edge (38 px reference), warm background, horizontal content inset, and a small centered grabber where shown. Context menus and confirmation sheets should preserve action order and destructive affordance from their screen. Modals use a translucent scrim. Follow iOS back/dismiss behavior while keeping Android/system back behavior accessible.

### Navigation and iconography

The design uses simple outline icons with rounded strokes, typically 1.9 px in a 24 px viewBox. Common action hit areas are 44 px; glyphs are usually 20–24 px. Use a consistent icon family and map icons to the reference; do not mix filled and outlined metaphors arbitrarily. Navigation controls use rounded translucent capsules in some contexts and a floating rounded bottom tab container. `cupertino_icons` exists in the project, but the HTML's line icons are custom-looking; choose icons by visual comparison rather than assuming the package's glyphs match.

## 7. Light and dark appearance

The HTML contains complete light screens and four dark variants: Cookbook, recipe details, cooking mode, and Shopping list. The Dart theme currently exposes light and dark `ThemeData`, and `main.dart` follows system appearance. Implement both themes from the token files; verify every supported component in both, and derive the rest of the dark palette from the CSS variables in the reference. Do not assume all component colors invert mechanically.

## 8. Responsive layout and accessibility

The 393 × 852 design is a narrow phone composition with safe-area/status-bar space and bottom actions. On supported sizes, use safe areas, scrollable content, flexible widths, and bottom insets; preserve content order and touch affordances. Avoid fixed screen-height positioning except for intentional overlays/CTAs, and ensure scroll content remains reachable when keyboard or system bars appear.

Support text scaling without clipping or hiding actions. Provide semantic labels for icon-only actions, meaningful reading order, visible focus, and state descriptions for toggles, selected chips, checkboxes, and progress. Color alone must not communicate success, error, or selection. Keep contrast at least appropriate to platform accessibility requirements; where that requires a small deviation from translucent reference colors, prioritize readable interaction states and record the deviation during visual review.

## 9. Consistency rules

1. HTML decides what a screen looks like; theme files centralize shared values.
2. Reuse semantic styles and dimensions before introducing screen-local constants.
3. Screen-specific deviations need a clear matching HTML example.
4. Keep images, overlays, and content tints distinct from the UI palette.
5. Do not add gradients or decorative effects unless they appear in the referenced screen.
6. Do not use default Material component styling when it visibly conflicts with the reference.
7. Track font asset availability as a fidelity dependency, not as permission to substitute.

