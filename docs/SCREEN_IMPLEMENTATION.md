# Crave — Screen Implementation Specification

## 1. Purpose

Use this workflow to implement the 57 reference screens in small, reviewable increments. The HTML file is the visual/interaction specification. The PRD describes product evidence; [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) describes global styling; [ARCHITECTURE.md](ARCHITECTURE.md) and [CODING_STANDARDS.md](CODING_STANDARDS.md) define implementation boundaries.

Do not implement all 57 screens in one task or one large widget. Deliver a coherent slice, validate it, and then proceed. Shared foundations should be built only when a selected slice needs them.

## 2. Screen implementation process

For each screen or tightly coupled small flow:

1. **Locate the exact screen.** Search its numbered label in `Crave iOS design, 57 screens.html`. Inspect its full markup, class rules, inline overrides, and neighboring screens that establish entry/exit behavior. Do not rely only on a screenshot or the first CSS rule.
2. **Map behavior.** List visible controls, states, content, validation, empty/loading/error/success variants, and expected actions. Mark missing behavior as an assumption/open question before coding.
3. **Identify reuse.** Compare relevant screens and identify existing shared components. Keep feature-specific components in that feature. Propose core sharing only when two features need the same behavior and visual contract.
4. **Plan files.** Create the screen in `presentation/screens/`; create a separate file for every custom widget in `presentation/widgets/` (or shared core if genuinely shared). No private widget shortcuts.
5. **Implement UI.** Use centralized theme tokens. Keep the screen file focused on composition and provider reads; keep business logic in feature application/domain code.
6. **Implement interactions.** Connect controls to real state and the central router. Add form validation, cancellation, retry, permission alternatives, and destructive-action behavior as evidenced or explicitly decided.
7. **Cover states.** Implement all relevant empty/loading/error/success states rather than a single happy-path mockup.
8. **Run the application.** Use the supported target/device and verify the actual flow end to end.
9. **Compare visually.** Compare at the HTML reference size first, then other supported sizes. Review light/dark as applicable.
10. **Correct differences.** Fix layout, typography/assets, spacing, radii, state presentation, insets, and behavior before calling the screen done.
11. **Verify tests and analysis.** Run formatter, analyzer, focused tests, and relevant broader checks according to the implementation change.
12. **Update the tracker.** Mark the screen verified only after visual and functional checks pass and relevant test results are recorded.

## 3. Implementation checklist

### Before coding

- [ ] Read the matching PRD requirements and open questions.
- [ ] Inspect the complete target HTML and its shared CSS.
- [ ] Identify previous/next entry points and related states/screens.
- [ ] Record screen-specific measurements and assets not represented by global tokens.
- [ ] Confirm interactions and data needed; separate known details from assumptions.
- [ ] Identify candidate shared widgets and avoid premature abstraction.
- [ ] Define one focused implementation slice and acceptance criteria.

### During implementation

- [ ] Screen is a composition of focused components, not a monolithic widget.
- [ ] Every custom widget class has one public, descriptively named Dart file.
- [ ] Screen-specific widgets remain in their feature; truly cross-feature widgets live in core.
- [ ] Theme colors, typography, dimensions, spacing, and radii come from central tokens.
- [ ] UI obtains state via Riverpod and sends intent to notifiers; widget code contains no business rules.
- [ ] Async, validation, empty, and error states are explicit.
- [ ] Navigation uses the central router boundary.
- [ ] Accessibility labels, focus order, text scaling, and semantic selected/checked state are present.
- [ ] No unsupported feature or invented content was added.

## 4. Visual verification checklist

- [ ] Reference viewport and device safe areas are understood.
- [ ] Background, surfaces, text colors, and dark mode match the correct variant.
- [ ] Correct font assets/families and weights are used; any missing asset is reported rather than silently substituted.
- [ ] Text size, weight, line height, wrapping, and letter spacing match the reference.
- [ ] Screen margins, section gaps, alignment, and content density match.
- [ ] Button/input dimensions, radius, padding, and hierarchy match.
- [ ] Cards, rows, dividers, sheets, scrims, shadows, and icon strokes match.
- [ ] Images/crops and overlays match the referenced composition.
- [ ] Fixed/bottom actions remain reachable above system insets and keyboard.
- [ ] No overflow or clipped content appears at reference size or supported text scales.
- [ ] Deviations are listed with cause and resolution.

## 5. Functional verification checklist

- [ ] Each control performs the expected action and has correct enabled/disabled state.
- [ ] Form validation and incomplete-data behavior match the flow.
- [ ] Loading/progress, success, empty, and failure states can be reached.
- [ ] Cancel, back, retry, undo, and permission-off alternatives behave correctly.
- [ ] Data entered before recoverable failure is retained.
- [ ] Navigation entry, return, and tab behavior work without losing inappropriate state.
- [ ] Destructive actions have the agreed confirmation/undo and retention behavior.
- [ ] Accessibility semantics expose purpose and state to assistive technology.
- [ ] Relevant provider, widget, and integration tests pass.

## 6. Responsive behavior

The 393 × 852 HTML canvas is the baseline, not a fixed production device size. Keep content scrollable where needed, respect safe areas, and avoid placing important controls at absolute coordinates without a responsive/inset-aware reason. Verify narrow/wide supported layouts, keyboard-visible forms, landscape only if supported, and larger text. Preserve the design's hierarchy rather than shrinking the whole canvas.

## 7. Reusable component rules

- Reuse an existing component when it already has the same behavior and visual contract.
- Keep screen-specific components next to the feature's screens. Sharing a color or shape alone does not make a component global.
- Promote a component to `core/presentation/widgets` when multiple features use the same API and behavior and the component has no feature-specific meaning.
- Keep semantic actions and accessibility in the component; accept data and callbacks rather than reaching into unrelated providers.
- Each custom widget class is in its own file, even if used only once. See [CODING_STANDARDS.md](CODING_STANDARDS.md).
- Avoid premature generic components with many flags; prefer small variants with a clear design-system role.

## 8. Progress tracking

Track each screen using these consistent statuses: **Not started** (no implementation), **In progress** (some required work remains), **Implemented** (code exists but has not passed verification), **Functionally verified** (required interactions and tests passed), **Visually verified** (compared against the reference at the target viewport), **Complete** (all required UI, behavior, navigation, tests, and visual checks passed). A screen is Complete only when every required dimension is verified. Record test/device evidence and deviations in the implementation review.

This tracker separates source implementation from reachability and runtime/visual verification. Screens 9–19 have dedicated paths for link import, no-result fallback, camera/screenshot OCR, manual recipe entry, ingredient review, yield, timers, and cover photos. Collections start empty; Shopping and Profile are still placeholders. No simulator/device interaction or visual comparison against the HTML has been recorded, so these screens remain **In progress** until those checks are done. See [ARCHITECTURE.md](ARCHITECTURE.md) and [PRD.md](PRD.md) for current boundaries and product requirements.

## Add recipe audit and implementation plan (screens 9–19)

All recipe sources now use the same five-stage wizard (Screens 14, 16, 17, 18, and 19). Link imports and OCR prefill the recipe step with details the source actually provided; manual entry starts blank. The separate Paste text entry was removed because it duplicated recipe writing. Users can paste directly into the wizard fields when needed. Missing timing/yield values stay unset, and no example recipe or sample metadata is seeded.

| Screen | Required behavior and acceptance |
|---|---|
| 09 · Add a recipe | Offer Paste a link, Scan a page, Choose a screenshot, and Write it yourself. Link, scan, and screenshot conversions enter the same five-stage wizard; manual writing starts blank. |
| 10 · Paste a link | Validate an HTTP(S) URL, show extracted recipe details when available, and open the five-stage wizard prefilled with source data. Save link only persists the URL. |
| 11 · Finding the recipe | Show the four real import stages while the request/parser runs; closing hides progress while work continues, and Cancel import aborts and returns to the link screen. |
| 12 · No recipe found | Explain that recipe details were not found; Save as a link persists the URL; Write it yourself opens the wizard with the source URL attached. |
| 13 · Scan a page | Camera capture goes through Screen 50 crop review and on-device reading; screenshot selection goes directly to on-device reading. Both prefill the wizard from recognized text. |
| 14 · Write it yourself | Start the five-stage wizard with blank recipe fields; Add ingredient appends a blank row. Imported source data prefills these fields without invented values. |
| 15 · Reading your recipe | Recognize image text on-device, show the detected text preview, and continue to the five-stage wizard with ingredient/method extraction. |
| 16 · Method | Add, remove, reorder, and edit steps; attach or remove a per-step timer; persist the step order and timer values. |
| 17 · Yield | Offer portions, batches, and items controls. Start unset; only persist a count after the user changes it. |
| 18 · Review | Show the entered ingredients and method, identify missing amounts, support setting an amount, and allow “Save now, fix later.” |
| 19 · Cover photo | Offer Camera, Library, Remove, Skip, and Save recipe. Show the selected photo without cropping away its edges. |

Remote page extraction remains best-effort: recipe JSON-LD and available YouTube description text are parsed. A failed page load uses Screen 40; a successfully loaded page or video without recipe details uses Screen 12. Screen 13 uses native still-image camera/gallery selection; Screen 50 supports manual crop bounds, while automatic page-edge detection and perspective correction are not implemented. Screen 39 is no longer a separate entry screen; its text-paste action was removed in favor of the common wizard.

Retryable link loading failures use Screen 40. Camera and photo rationale/settings recovery use Screens 37, 38, 41, and 51. Screen 50 provides a draggable crop rectangle before scan OCR; it does not perform automatic page-edge detection or perspective correction.

## Next implementation sequence

After recipe entry is verified on device, continue in the existing reference UI order without redesigning its screens:

1. **Collections:** connect collections to the persisted cookbook `Recipe` model, persist collection membership, and finish create, rename, delete, and add/remove recipe actions. Keep the initial state empty and show only user-created collections and recipes.
2. **Shopping:** implement the reference shopping-list flow from recipe ingredients, with editable quantities and checked items saved locally. Do not prefill sample groceries.
3. **Profile:** implement only profile/settings actions evidenced by the reference, with local privacy/storage information and functioning controls. Do not invent account details or seed a sample user.
4. **Verification:** compare each flow with the reference screens and verify persistence, empty states, and navigation on device before marking it complete.

| # | Exact screen name | Screen status | UI | Functionality | Navigation | Tests | Visual verification | Outstanding issues / dependencies |
|---:|---|---|---|---|---|---|---|---|
| 01 | Launch screen | In progress | Implemented | Implemented | Implemented | Passed | Not started | One-second automatic transition; visual comparison outstanding. |
| 02 | Welcome | In progress | Implemented | Implemented | Implemented | Passed | Not started | Visual comparison outstanding; benefit icons are Material glyph approximations of reference SVGs. |
| 03 | Cookbook home | In progress | Empty and populated recipe layouts implemented | Add paths save links or local recipes | Main shell connected; other tabs available | Existing coverage; new flows not verified | Not started | Small local recipe store added; visual comparison pending. |
| 04 | Search | Implemented | Search UI and local title/ingredient filtering implemented | Filtering and recent queries implemented | Registered route | Not recorded | Not started | Search now reads locally saved recipes; behavior not verified. |
| 05 | Swipe actions | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 06 | Long-press menu | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 07 | Collections | In progress | Empty state and create/rename/delete UI implemented | In-memory actions; no seeded collection or recipe data | Main shell connected | Not run this turn | Not started | Persist collection data and connect to saved cookbook recipes. |
| 08 | Inside a collection | In progress | Collection detail UI implemented | Collection membership model exists but cookbook candidate list is empty | Collection route registered | Not run this turn | Not started | Connect actual saved recipes and persist add/remove actions. |
| 09 | Add a recipe | In progress | Four reference entry choices; standalone Paste text removed | Link, scan, screenshot, and manual writing all continue through the same five-stage wizard | Add sheet connected from Cookbook | Static analysis only this turn | Not started | Device path verification and visual comparison remain. |
| 10 | Paste a link | In progress | URL form and source-derived recipe preview | Parses JSON-LD and available YouTube description text; conversion prefills the five-stage wizard; Save link only persists locally | Progress, preview, Screen 12 or retryable failure Screen 40 | Static analysis only this turn; network paths not tested | Not started | Remote compatibility, duplicate/error states, and visual comparison need runtime review. |
| 11 | Finding the recipe | In progress | Dedicated staged progress screen | Stages follow fetch, HTML read, recipe search, and structuring; close leaves work running; Cancel aborts | Returns to link flow | Static analysis only this turn; cancellation not exercised | Not started | Verify abort behavior, timing, and layout on device. |
| 12 | No recipe found | In progress | Dedicated no-result state with Save as a link and Write it yourself actions | Save as a link persists URL; manual writing opens the shared wizard and keeps source URL | Returns to link flow/Cookbook after save | Static analysis only this turn; fallback not exercised | Not started | Compare icon/copy/spacing and verify no-result paths. |
| 13 | Scan a page | In progress | Camera capture with Screen 50 crop review; screenshot picker retains full-image preview | Scan and screenshot OCR prefill the same five-stage wizard | Add sheet and Screen 37/38 permissions connected | Static analysis only this turn; camera/OCR not exercised | Not started | Verify camera, crop, picker permissions, and OCR on device. |
| 14 | Write it yourself | In progress | Five-stage wizard with separate ingredient amount/name rows; blank for manual entry, source-filled for imports | Link, scan, screenshot, and manual routes all use this wizard; only source-provided metadata is prefilled | Add sheet connected | Static analysis only this turn; interactions not exercised | Not started | Visual/device review and ingredient keyboard behavior. |
| 15 | Reading your recipe | In progress | Separate on-device reading view with text preview and cancel/retry | OCR result is split into ingredient/method fields and continues into the shared wizard | Scan and screenshot paths connected | Static analysis only this turn; OCR not exercised | Not started | Verify text recognition and fallback behavior on printed and screenshot samples. |
| 16 | Method | In progress | Separate method step rows, add/remove/reorder controls, timer chips | Drag reorders steps; optional timer minutes persist with recipe | Wizard stage 2 | Static analysis only this turn; interactions not exercised | Not started | Verify timer editing and reordering on device. |
| 17 | Yield | In progress | Portions/batches/items selector with increment/decrement | Yield remains null until the user sets a count | Wizard stage 3 | `flutter analyze`; Android and iOS builds passed; interactions not exercised | Not started | Verify unit labels and count persistence. |
| 18 | Review | In progress | Ingredient/method review with missing-amount prompts | Add amount and Save now, fix later actions are wired | Wizard stage 4 | `flutter analyze`; Android and iOS builds passed; interactions not exercised | Not started | Verify dialog/edit/save behavior and review overflow. |
| 19 | Cover photo | In progress | Optional square add tile, full photo preview, Camera/Library/Remove, Skip | Photo copied into app storage; fit contains the complete image | Wizard final stage; paste form has compact photo tile | `flutter analyze`; Android and iOS builds passed; picker not exercised | Not started | Verify picker permissions, persistence after relaunch, and reference fit on device. |
| 20 | Recipe details | In progress | Local recipe title, optional category/time/yield, image, ingredients, and method view implemented | Reads saved recipes without inventing missing metadata | Recipe route registered | Static analysis and iOS build passed; interaction not verified | Not started | Serving adjustment, editing, and visual comparison remain. |
| 21 | Adjust servings | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 22 | Notification permission | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 23 | Cooking mode | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 24 | Timer on the lock screen | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 25 | Finished cooking | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 26 | Personal notes | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 27 | Shopping list | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 28 | Export recipe | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 29 | Profile | Implemented | Placeholder UI exists | No profile actions wired | Present in source; primary-tab destination pending | Not recorded | Not started | Empty placeholder; preferences, saved links, and backup destinations are absent. |
| 30 | Preferences | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 31 | Backup and restore | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 32 | Empty cookbook | In progress | Empty illustration, copy, entry actions, and tab bar implemented | Paste-link and all Add recipe entry paths connected | Cookbook selected in the main shell | Existing coverage; new flows not verified | Not started | Camera/photo behavior, link import, and OCR need verification/implementation. |
| 33 | Deleted, with Undo | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 34 | Recently deleted | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 35 | Offline | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 36 | Duplicate found | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 37 | Camera permission | In progress | Reference rationale copy and Continue/Not now actions | Continue proceeds to camera picker; denial routes to Screen 41 | Scan entry | Static analysis only; permission not exercised | Not started | Verify native permission prompt and layout on device. |
| 38 | Photos permission | In progress | Reference rationale copy and Choose a photo/Not now actions | Choose a photo proceeds to screenshot picker; denial routes to Screen 51 | Screenshot entry | Static analysis only; permission not exercised | Not started | Verify picker permission behavior and layout on device. |
| 39 | Paste text | Merged into Screen 14 | No separate Paste text screen; users can paste into the wizard's editable fields | Text entry follows the same method, yield, review, and cover stages | Screen 09 no longer has a separate Paste text choice | Static analysis only this turn | Not started | Reference Screen39 remains in the HTML but is intentionally not a separate app flow. |
| 40 | Link import failed | In progress | Retry and Save link only actions | Retry re-runs import; save persists URL | Retry returns to progress; save returns to Cookbook | Static analysis only; network failure not exercised | Not started | Verify failure classification and save/retry behavior on device. |
| 41 | Camera access off | In progress | Reference copy with Open Settings/Write it yourself | Settings return retries camera; manual writing opens the shared wizard | Camera denial flow | Static analysis only; settings not exercised | Not started | Verify settings return and native permission state on device. |
| 42 | Saved links | Implemented | List, empty, loading, error, open/copy/remove actions implemented | Saved links persist locally | Route registered; Cookbook header shortcut removed per user direction | Not verified | Not started | No visible entry point currently; external link opening and persistence need device verification. |
| 43 | New collection | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 44 | Add shopping item | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 45 | Shopping, empty | Implemented | Placeholder empty state exists | No shopping-list behavior wired | Present in source; primary-tab destination pending | Not recorded | Not started | Empty placeholder; add-item flow and persistent list are absent. |
| 46 | Collection, empty | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 47 | Search, no results | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 48 | Add to collection | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 49 | Collection options | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 50 | Scan, check and crop | In progress | Selected scan photo with draggable crop corners, Use scan and Retake | Use scan writes a cropped image for OCR; Retake reopens camera | Screen 13 scan path | Static analysis only; crop not exercised | Not started | Verify crop interaction and image orientation on device. |
| 51 | Photos access off | In progress | Reference copy with Open Settings/Write it yourself | Settings return retries photo selection; manual writing opens the shared wizard | Photo denial flow | Static analysis only; settings not exercised | Not started | Verify settings return and native permission state on device. |
| 52 | Notifications off | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 53 | Your name | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 54 | Cookbook home (dark) | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 55 | Recipe details (dark) | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 56 | Cooking mode (dark) | Not started | Not started | Not started | Not started | Not started | Not started | — |
| 57 | Shopping list (dark) | Not started | Not started | Not started | Not started | Not started | Not started | — |

Do not mark duplicate dark-mode screens complete merely because their light counterpart is done; verify color contrast, surfaces, image overlays, and interactive states independently.

## 9. Architecture review at the Launch, Welcome, and Cookbook entry milestone

- Feature ownership is clean: launch branding lives in `features/launch`, and welcome-only benefit content lives in `features/welcome`.
- `savedLinksProvider` owns the asynchronous saved-link state and depends on `LocalSavedLinkStore`; the screen does not access platform preferences directly.
- `CraveLogoMark` and `WelcomeBenefitRow` are feature-specific and should remain feature-local. No shared core component is justified yet.
- Navigation currently has four named routes plus an unmounted four-tab shell. The central router boundary is still adequate; do not add a router package or tab-state abstraction yet.
- The local store is justified by the reference's Save link only action. It is not a recipe database and should not be stretched to store complete recipe records.
- The Welcome layout uses fixed vertical offsets; verify short screens and larger text before marking visually verified. Resolve CTA destination as the add-recipe flow is implemented.

