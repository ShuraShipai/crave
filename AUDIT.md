# Crave Flutter Project Audit

**Audit date:** 2026-11-27  
**Scope:** Read-only inspection of Flutter source, dependencies, tests, project documentation, and the 57-screen HTML reference. No app code was changed.  
**Design source inspected:** `/Users/shurashipai/Projects/design_all/crave/crave_design/Crave iOS design, 57 screens.html` (57 numbered screens; the requested `crave-ios-design.html` filename was not present).  
**Verification boundary:** This report is based on source inspection. Tests were not run during this audit. `docs/SCREEN_IMPLEMENTATION.md` records passing widget tests for the Launch, Welcome, Cookbook, Add Recipe, and Paste a link flows.

## 1. Executive summary

There are four named routes and four routed screen classes: Launch, Welcome, Cookbook home, and Paste a link. An Add a recipe bottom sheet is opened from Cookbook home but is not a named route. The implemented cookbook route is currently a first-run/empty cookbook presentation; the populated recipe browsing home from the design is not implemented.

The only end-to-end feature slice is saving a validated HTTP(S) URL locally through `shared_preferences`. It does not fetch or parse recipes. Scan, photo/screenshot, pasted text, and manual recipe entry are disabled entry points. There is no recipe model, recipe repository, cookbook persistence, or recipe data.

The project has a centralized theme foundation and uses Riverpod for the saved-link workflow. Navigation is centralized through Flutter's built-in `Navigator` and `MaterialPageRoute`. The separate four-slot `AppNavigationShell` is not wired into startup; the current Cookbook tab bar is a Cookbook-specific visual component with only Cookbook enabled.

## 2. Screen and route inventory

Status meanings for this audit:

- **NOT STARTED** — no corresponding Flutter screen/state implementation found.
- **UI ONLY** — presentation exists but no working product behavior is wired.
- **UI + PARTIAL LOGIC** — some intended interactions work, while important behavior or destinations remain unavailable.
- **COMPLETE** — UI and the functionality represented by the implemented screen work. This does not imply visual verification against the HTML unless stated.

### Routed screens

| Screen | File and class | Route name | Status | Audit notes |
|---|---|---|---|---|
| Launch screen | `lib/features/launch/presentation/screens/launch_screen.dart` — `LaunchScreen` | `/` (`AppRouteNames.root`) | **COMPLETE** | Shows the branded mark, then replaces itself with Welcome after a one-second timer. |
| Welcome | `lib/features/welcome/presentation/screens/welcome_screen.dart` — `WelcomeScreen` | `/welcome` (`AppRouteNames.welcome`) | **UI + PARTIAL LOGIC** | Benefit content and CTA render; the app route sends Get started to Cookbook home. This skips the recipe-entry chooser implied by the first-use journey. |
| Cookbook home | `lib/features/cookbook/presentation/screens/cookbook_home_screen.dart` — `CookbookHomeScreen` | `/cookbook` (`AppRouteNames.cookbookHome`) | **UI + PARTIAL LOGIC** | Home header, search field, empty cookbook content, tab bar, and add paths are present. Search and the non-Cookbook tabs have no working destinations; featured/recent recipe content is absent. |
| Paste a link | `lib/features/cookbook/presentation/screens/paste_link_screen.dart` — `PasteLinkScreen` | `/cookbook/paste-link` (`AppRouteNames.pasteLink`) | **UI + PARTIAL LOGIC** | Validates and saves an HTTP(S) URL locally, handles exact duplicate URLs, and returns success to Cookbook. Convert to recipe is disabled. |

### Implemented modal/state without a separate route

| Design screen/state | File and class | Route name | Status | Audit notes |
|---|---|---|---|---|
| Add a recipe | `lib/features/cookbook/presentation/widgets/add_recipe_sheet.dart` — `AddRecipeSheet` | None; modal from `/cookbook` | **UI + PARTIAL LOGIC** | Paste a link opens its route. Scan a page, Choose a screenshot, Paste text, and Write it yourself are disabled. |
| Empty cookbook | `CookbookHomeScreen` plus `empty_cookbook_illustration.dart` and `empty_cookbook_actions.dart` | `/cookbook` state | **UI + PARTIAL LOGIC** | The illustration, copy, actions, and selected Cookbook tab are implemented. Only paste-link entry can complete a save; other import methods are unavailable. |

### All 57 reference screens and Flutter coverage

Screen 03 has a partial Flutter counterpart: the header and search affordance exist, but the reference's featured recipe and recently-added recipe content are absent. Screen 32 is implemented as the empty state of the same Cookbook screen, not as a separate route. Screens 54–57 are the design's dark variants.

| # | Exact HTML screen label | Flutter status | Flutter counterpart |
|---:|---|---|---|
| 01 | Launch screen | **COMPLETE** | `LaunchScreen` at `/` |
| 02 | Welcome | **UI + PARTIAL LOGIC** | `WelcomeScreen` at `/welcome` |
| 03 | Cookbook home | **UI + PARTIAL LOGIC** | `CookbookHomeScreen` at `/cookbook`; populated recipe sections absent |
| 04 | Search | **NOT STARTED** | No search screen; home search field is read-only |
| 05 | Swipe actions | **NOT STARTED** | None |
| 06 | Long-press menu | **NOT STARTED** | None |
| 07 | Collections | **NOT STARTED** | None |
| 08 | Inside a collection | **NOT STARTED** | None |
| 09 | Add a recipe | **UI + PARTIAL LOGIC** | `AddRecipeSheet`; only Paste a link works |
| 10 | Paste a link | **UI + PARTIAL LOGIC** | `PasteLinkScreen` at `/cookbook/paste-link`; save only, no conversion |
| 11 | Finding the recipe | **NOT STARTED** | None |
| 12 | No recipe found | **NOT STARTED** | None |
| 13 | Scan a page | **NOT STARTED** | Disabled row only; no scan screen |
| 14 | Write it yourself | **NOT STARTED** | Disabled row only; no editor |
| 15 | Reading your recipe | **NOT STARTED** | None |
| 16 | Method | **NOT STARTED** | None |
| 17 | Yield | **NOT STARTED** | None |
| 18 | Review | **NOT STARTED** | None |
| 19 | Cover photo | **NOT STARTED** | None |
| 20 | Recipe details | **NOT STARTED** | None |
| 21 | Adjust servings | **NOT STARTED** | None |
| 22 | Notification permission | **NOT STARTED** | None |
| 23 | Cooking mode | **NOT STARTED** | None |
| 24 | Timer on the lock screen | **NOT STARTED** | None |
| 25 | Finished cooking | **NOT STARTED** | None |
| 26 | Personal notes | **NOT STARTED** | None |
| 27 | Shopping list | **NOT STARTED** | None |
| 28 | Export recipe | **NOT STARTED** | None |
| 29 | Profile | **NOT STARTED** | None |
| 30 | Preferences | **NOT STARTED** | None |
| 31 | Backup and restore | **NOT STARTED** | None |
| 32 | Empty cookbook | **UI + PARTIAL LOGIC** | Empty state in `CookbookHomeScreen` at `/cookbook` |
| 33 | Deleted, with Undo | **NOT STARTED** | None |
| 34 | Recently deleted | **NOT STARTED** | None |
| 35 | Offline | **NOT STARTED** | None |
| 36 | Duplicate found | **NOT STARTED** | None; duplicate URL handling is not a recipe duplicate screen |
| 37 | Camera permission | **NOT STARTED** | None |
| 38 | Photos permission | **NOT STARTED** | None |
| 39 | Paste text | **NOT STARTED** | Disabled row only; no text-entry screen |
| 40 | Link import failed | **NOT STARTED** | None; there is no link import/conversion operation |
| 41 | Camera access off | **NOT STARTED** | None |
| 42 | Saved links | **NOT STARTED** | URLs persist, but no saved-links list screen exists |
| 43 | New collection | **NOT STARTED** | None |
| 44 | Add shopping item | **NOT STARTED** | None |
| 45 | Shopping, empty | **NOT STARTED** | None |
| 46 | Collection, empty | **NOT STARTED** | None |
| 47 | Search, no results | **NOT STARTED** | None |
| 48 | Add to collection | **NOT STARTED** | None |
| 49 | Collection options | **NOT STARTED** | None |
| 50 | Scan, check and crop | **NOT STARTED** | None |
| 51 | Photos access off | **NOT STARTED** | None |
| 52 | Notifications off | **NOT STARTED** | None |
| 53 | Your name | **NOT STARTED** | None |
| 54 | Cookbook home | **NOT STARTED** | Dark variant; theme supports dark colors, but no implemented populated Cookbook content to verify |
| 55 | Recipe details | **NOT STARTED** | Dark variant; no screen counterpart |
| 56 | Cooking mode | **NOT STARTED** | Dark variant; no screen counterpart |
| 57 | Shopping list | **NOT STARTED** | Dark variant; no screen counterpart |

Screens with no Flutter counterpart yet: **04–08, 11–31, and 33–57** (51 screens). Screen 03 is only partially represented, and screen 32 is represented as an in-route state.

## 3. Foundation check

### Theme and design tokens

**Present:** a shared token/theme foundation in `lib/core/theme/`:

- `app_colors.dart` — semantic light/dark colors and status colors.
- `app_typography.dart` — type scale and Fraunces, DM Sans, Caveat family names.
- `app_spacing.dart`, `app_dimensions.dart`, and `app_radius.dart` — spacing, common sizing, and shape values.
- `app_theme.dart` — Material 3 light/dark themes, buttons, fields, cards, sheets, dialogs, and snack bars.

**Gaps:** the referenced font files are not bundled, so named font families can fall back to system fonts. There is no shadow token file; screen-specific shadows are inline. Repeated system-bar styling appears in multiple screen files. The app generally uses tokens, but several one-off dimensions and colors remain local.

### Reusable UI components

There are reusable components, mostly feature-specific:

- `AddRecipeMethodRow`, `AddRecipeSheet`, `EmptyCookbookActions`, `EmptyCookbookIllustration`, and `CookbookTabBar` under `features/cookbook/presentation/widgets/`.
- `CraveLogoMark` and `WelcomeBenefitRow` under their owning features.
- `AppNavigationShell` under `app/router/`.
- Material theme-level button/input/card/sheet styles.

There is no app-wide custom button/card/field component API. The bottom-sheet and Cookbook tab treatments are feature/shell components. `CookbookTabBar` displays disabled destinations; `AppNavigationShell` uses a separate Material `NavigationBar` treatment and is not wired into app startup. Avoid promoting components to `core` until a second feature needs the same behavior and visual contract.

### Navigation and routing

- Package: Flutter SDK `Navigator`, `MaterialApp`, and `MaterialPageRoute`; no routing package.
- Four named route constants: `/`, `/welcome`, `/cookbook`, `/cookbook/paste-link`.
- One central `AppRouter.onGenerateRoute` resolves those routes.
- Launch timer pushes Welcome by replacement. Welcome pushes Cookbook home. Cookbook opens Paste a link with a result, then shows a success snackbar when saved.
- AddRecipeSheet is a modal initiated from the Cookbook route.
- The four-slot `AppNavigationShell` helper is not mounted. The current Cookbook tab bar is part of the home UI, and only Cookbook is enabled.
- No route arguments are used.

Routing is internally consistent at the small current scale. A single `app_router.dart` and `route_names.dart` will become contention points once multiple screen groups add routes.

### State management

Riverpod (`flutter_riverpod`) is the chosen shared approach and `ProviderScope` wraps the app. `savedLinksProvider` is an `AsyncNotifierProvider` in the Cookbook application layer. The storage dependency is injectable through `localSavedLinkStoreProvider`. PasteLinkScreen watches/reads this workflow through `ConsumerStatefulWidget`; `_isSaving` and text editing are route-local widget state. Static screens use callbacks and have no providers. No second state-management package is present.

### Data, persistence, and mock data

- No recipe entity/model, recipe repository, recipe database, or complete recipe persistence exists.
- `SavedLinkStore` and `LocalSavedLinkStore` store string URLs in `SharedPreferencesAsync` under `crave.saved_recipe_links`.
- URL validation accepts HTTP/HTTPS URLs with a non-empty host. Duplicate handling is exact normalized `Uri.toString()` string equality, not recipe/content duplicate detection.
- No mock recipe collection was found. Cookbook copy and first-run state are hardcoded. `_FakeSavedLinkStore` in `test/widget_test.dart` is test-only.
- There is no link fetcher/parser, image/OCR integration, camera/photo integration, notification service, or backup/export layer.

### Duplicated code and hardcoded values

- Status bar/system navigation bar styling is repeated in Launch, Welcome, Cookbook, and Paste a link.
- Welcome and Cookbook both construct clay CTA shadows inline; secondary button styling is also repeated locally instead of using a named shared component/variant.
- `AppNavigationShell` and `CookbookTabBar` duplicate four destination labels/icons but have different selection and interaction behavior. The former is generic and unmounted; the latter is Cookbook-local and inert for three destinations.
- `EmptyCookbookIllustration` intentionally contains illustration-specific colors and geometry. Those should remain local unless they become general UI colors.
- Screen-specific literals remain for Welcome positioning, Cookbook header/CTA layout, add-sheet padding, row sizing, icon-medallion sizing, blur/shadow values, and some radii. Prefer existing tokens for repeated app-wide values; do not create tokens for isolated illustration geometry.
- Cookbook greeting (`Good evening`) and all empty-state content are literal, not derived from time, profile, or persisted recipe state.

## 4. Functionality gaps and stubs

### Finished-looking screens

- **Welcome:** visually complete; Get started navigates to Cookbook home rather than opening the Add a recipe flow. The local-storage/link-fetching statement is displayed as copy; saved URLs are local, but link fetching does not exist and recipes are not stored.
- **Cookbook home:** currently the empty Cookbook presentation. Search is a read-only `TextField`; there is no search route or action. There are no actual recipes, featured pick, or recently added list. The greeting is fixed. Other tab destinations show disabled UI.
- **Add a recipe sheet:** only Paste a link is active. Scan a page, Choose a screenshot, Paste text, and Write it yourself have null callbacks and disabled styling.
- **Paste a link:** Save link only works, with blank/invalid URL validation, duplicate detection, local persistence, failure snackbar, route return, and success snackbar. Convert to recipe is disabled. There is no source preview, progress, cancellation, fetch failure, or parsed recipe result.
- **CookbookTabBar:** three of four tabs are deliberately disabled; `AppNavigationShell` is an unused alternative navigation implementation.
- No TODO/FIXME markers were found in `lib/` during this scan. The unavailable methods are explicitly represented as null callbacks rather than hidden TODO stubs.

### Recipe intake end-to-end status

| Intake path | Current status | What works | Missing to complete the design journey |
|---|---|---|---|
| Paste link | **UI + PARTIAL LOGIC** | Open form, validate HTTP(S), save URL locally, reject exact duplicate, return success. | Fetch/extract/parse pipeline, preview, progress/cancel, failure/no-recipe states, recipe model/save, saved links list. |
| Scan page | **NOT STARTED** | Disabled row is displayed in AddRecipeSheet. | Permission explanation, camera capture, scan/crop/review, OCR/reading progress, editable parsed recipe, save. |
| Paste text | **NOT STARTED** | Disabled row is displayed in AddRecipeSheet. | Text entry/paste UX, parser/reading progress, parse errors, review/edit, recipe save. |
| Write yourself | **NOT STARTED** | Disabled row is displayed in AddRecipeSheet. | Editor stages, validation, method/yield/review/photo, draft state, recipe persistence. |
| Screenshot import | **NOT STARTED** | Disabled “Choose a screenshot” row is displayed. | Photo permission, picker, OCR/crop/review, edit, recipe save. |

## 5. Risks for parallel work

### Likely shared-file collisions

| Hotspot | Why multiple contributors will touch it | Risk control |
|---|---|---|
| `lib/app/router/app_router.dart` | Every newly navigable screen/flow currently registers here. | Assign one integration owner for route wiring; feature contributors provide screen constructors and route requirements. |
| `lib/app/router/route_names.dart` | Route identifiers are centralized in one enum/class. | One owner adds route constants in batches; agree names before implementation. |
| `lib/app/router/app_navigation_shell.dart` and Cookbook tab bar | Cookbook, Collections, Shopping, and Profile work will all depend on tab selection/back behavior. | Decide and implement one primary shell before parallel tab work; do not maintain two competing nav implementations. |
| `lib/core/theme/*` and `lib/core/theme/app_theme.dart` | Every screen needs theme values, shared component defaults, or typography fixes. | Freeze the existing tokens for parallel work; route new shared-token requests through one design-system owner. |
| Recipe domain/data APIs (not present yet) | Capture, details, cookbook, collections, shopping, cooking, backup, and export all need recipes. | Establish model, repository, IDs, persistence semantics, and test fake contracts first. |
| `pubspec.yaml` / `pubspec.lock` and generated platform registrants | Platform plugins or fonts alter shared dependency/platform files. | Integration owner handles dependency additions and generated files; avoid independent package edits by feature groups. |
| `lib/main.dart` / `CraveApp` | Provider overrides/bootstrap and app-level dependencies can attract cross-feature edits. | Keep app startup stable; use feature providers and a single composition owner. |
| `test/widget_test.dart` | It currently contains an end-to-end flow test that can be touched by all UI work. | Add feature-specific test files; reserve shared test changes for integration owner. |

### Shared pieces to establish before building screens in parallel

1. **Recipe contract:** stable recipe/ingredient/step/yield identifiers and types, repository interface, create/update/read/delete semantics, and deterministic fake implementation. Without this, independent screens will invent incompatible shapes.
2. **Persistence decision:** select the recipe store and migration approach; define whether saved links are part of a recipe or separate records and how duplicate detection relates to imports.
3. **Navigation contract:** choose the real tab shell and tab-state/back-stack behavior; decide how feature routes are registered. Keep a single owner for the current centralized router.
4. **Import boundaries:** define provider/controller APIs for link import, OCR/camera/photo inputs, cancellation, errors, and draft/review output. Decide which operations are on-device or network before copy makes privacy claims.
5. **Shared UI baseline:** keep the existing tokens and themes as source of truth; bundle approved font assets or record the fallback limitation. Add shared components only for genuine cross-feature contracts (for example, common form fields or async/error surfaces).
6. **Test seams:** establish fake repository/store conventions and let each feature own its tests. Agree the feature route and state boundaries before contributors write parallel integration tests.

## 6. Prioritized foundation work

| Priority | Work | Reason / deliverable |
|---|---|---|
| **P0** | Define recipe domain and repository boundary | Needed by almost every remaining feature; avoids separate models and incompatible persistence assumptions. Decide IDs, fields, operations, and fake API first. |
| **P0** | Select recipe persistence and migration strategy | Saved-link preferences are not suitable as a full recipe store. Choose based on requirements before data-dependent screens are built. |
| **P0** | Unify navigation around one active shell | Resolve unused `AppNavigationShell` versus the Cookbook-specific tab bar; establish selected-tab state, routing, and back behavior. |
| **P0** | Define import capability and privacy contracts | Link fetch, OCR, image selection, and camera affect permissions, platform integrations, failure states, and the displayed local/privacy claims. |
| **P1** | Make feature route integration low-conflict | Keep central route mapping but designate a route integrator or add a small feature-owned route registration seam once current scale warrants it. |
| **P1** | Settle typography asset delivery | The theme names Fraunces/DM Sans/Caveat but no font assets are bundled; this blocks credible visual parity. |
| **P1** | Add only repeated cross-feature UI primitives | Buttons, form fields, loading/error/retry states, and confirmations may recur; define them when at least two features share the same behavior/style. |
| **P2** | Consolidate truly global system-bar and elevation conventions | Remove repeated status-bar declarations and repeated CTA shadow style when screen comparisons show the same contract. |
| **P2** | Add visual verification workflow/artifacts | Current tracker shows no visual checks. Capture reference-size and dark-mode comparisons per screen; don't label implementation as visually complete based on widget tests. |

## 7. Proposed parallel work split

These groups are feature-area boundaries, not independent permission to edit shared routing or domain APIs. First complete the P0 contracts above. Then let a designated integration owner manage `app_router.dart`, `route_names.dart`, shell wiring, dependency manifests, and cross-feature integration tests. Each group should own feature-local screens, widgets, providers, data adapters, and test files.

| Group | Screens / design numbers | Owns | Shared-file coordination |
|---|---|---|---|
| **A. Recipe capture and import** | 09–19, 37–41, 50–51 | Add methods, link import, scan/photo/text intake, manual editor and review stages, permission/denied states. | Depends on recipe draft/model, import provider contract, and permission policy. Route changes go through integrator. |
| **B. Cookbook discovery and organization** | 03–08, 32–33, 36, 42–43, 46–49, 53 | Populated/empty cookbook, search, recipe list actions, collections, saved links, collection CRUD, name greeting, duplicate UI. | Depends on recipe repository and shared active tab shell. Avoid owning global route files; route requests go through integrator. |
| **C. Recipe viewing and cooking** | 20–26, 54–56 | Recipe detail, scaling, cooking mode, timer/permission handling, completion, notes, dark variants. | Depends on recipe read/update API, quantity rules, timer abstraction, and notification policy. Keep state under its feature. |
| **D. Shopping and personal data tools** | 27–31, 34–35, 44–45, 52, 57 | Shopping list, offline states, profile/preferences, backup/restore, recently deleted, export/share/print, related dark variant. | Depends on recipe persistence/export contracts and app settings; platform plugins coordinated centrally. Screen 44 is listed here because its workflow is shopping-owned. |

**Integration sequence:** group contracts first; build feature-local UI and state in parallel; have the integrator connect route names/shell and resolve shared dependencies; then run integrated tests and visual comparison. Create one test file per feature instead of competing in `test/widget_test.dart`.

## 8. Audit limitations

- Source was inspected, but tests were not executed in this read-only audit. Existing documentation reports widget tests passed; that result was not independently reproduced here.
- No simulator screenshot or rendered HTML comparison was performed, so no visual parity claim is made.
- The design reference uses “Choose a screenshot” where the audit request calls it screenshot import; the names refer to the same visible intake option.
- The route inventory lists registered named routes and separately identifies a modal, since a bottom sheet is not an `AppRouteNames` entry.
