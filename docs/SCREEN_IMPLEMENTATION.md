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

Track screen state in the implementation PR or issue list. Allowed statuses: **Not started**, **In progress**, **Visual review**, **Functional review**, **Verified**, **Blocked**. A status is not a substitute for evidence; record reviewer/device, relevant tests, and any unresolved deviations. Mark a screen **Verified** only after steps 1–12 are complete.

| # | Screen | Status |
|---:|---|---|
| 01 | Launch screen | Not started |
| 02 | Welcome | Not started |
| 03 | Cookbook home | Not started |
| 04 | Search | Not started |
| 05 | Swipe actions | Not started |
| 06 | Long-press menu | Not started |
| 07 | Collections | Not started |
| 08 | Inside a collection | Not started |
| 09 | Add a recipe | Not started |
| 10 | Paste a link | Not started |
| 11 | Finding the recipe | Not started |
| 12 | No recipe found | Not started |
| 13 | Scan a page | Not started |
| 14 | Write it yourself | Not started |
| 15 | Reading your recipe | Not started |
| 16 | Method | Not started |
| 17 | Yield | Not started |
| 18 | Review | Not started |
| 19 | Cover photo | Not started |
| 20 | Recipe details | Not started |
| 21 | Adjust servings | Not started |
| 22 | Notification permission | Not started |
| 23 | Cooking mode | Not started |
| 24 | Timer on the lock screen | Not started |
| 25 | Finished cooking | Not started |
| 26 | Personal notes | Not started |
| 27 | Shopping list | Not started |
| 28 | Export recipe | Not started |
| 29 | Profile | Not started |
| 30 | Preferences | Not started |
| 31 | Backup and restore | Not started |
| 32 | Empty cookbook | Not started |
| 33 | Deleted, with Undo | Not started |
| 34 | Recently deleted | Not started |
| 35 | Offline | Not started |
| 36 | Duplicate found | Not started |
| 37 | Camera permission | Not started |
| 38 | Photos permission | Not started |
| 39 | Paste text | Not started |
| 40 | Link import failed | Not started |
| 41 | Camera access off | Not started |
| 42 | Saved links | Not started |
| 43 | New collection | Not started |
| 44 | Add shopping item | Not started |
| 45 | Shopping, empty | Not started |
| 46 | Collection, empty | Not started |
| 47 | Search, no results | Not started |
| 48 | Add to collection | Not started |
| 49 | Collection options | Not started |
| 50 | Scan, check and crop | Not started |
| 51 | Photos access off | Not started |
| 52 | Notifications off | Not started |
| 53 | Your name | Not started |
| 54 | Cookbook home (dark) | Not started |
| 55 | Recipe details (dark) | Not started |
| 56 | Cooking mode (dark) | Not started |
| 57 | Shopping list (dark) | Not started |

Do not mark duplicate dark-mode screens complete merely because their light counterpart is done; verify color contrast, surfaces, image overlays, and interactive states independently.

