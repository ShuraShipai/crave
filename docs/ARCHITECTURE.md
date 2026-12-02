# Crave — Application Architecture

## 1. Architectural goals

Build the application incrementally around the recipe and cooking workflows shown in the HTML design, with predictable state, testable behavior, and feature ownership. Avoid introducing abstractions until a real feature needs them. Keep Flutter UI independent of persistence and platform plugins, and keep shared code feature-neutral.

The design reference defines product UI; this document defines implementation boundaries. See [PRD.md](PRD.md) for evidence and open requirements, [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) for visual rules, [SCREEN_IMPLEMENTATION.md](SCREEN_IMPLEMENTATION.md) for delivery workflow, and [CODING_STANDARDS.md](CODING_STANDARDS.md) for code conventions.

## 2. Technology decisions

- Flutter and null-safe Dart.
- Riverpod through `flutter_riverpod` is the one state-management system. It is installed and ready for feature implementation; the app-level `ProviderScope` is already in place, and feature providers belong with their owning feature.
- Use a feature-first tree. Each feature owns the presentation and state it needs.
- Use Flutter's built-in navigation APIs behind one `AppRouter` boundary initially. Do not scatter route strings or navigation decisions throughout widgets. Evaluate a routing package only if deep links, nested tab stacks, or route restoration require it; make that a documented dependency decision before adding it.
- Use the existing theme token files as the only app-wide design-token source.
- Keep native/plugin integrations behind data or platform-adapter boundaries.
- No backend, general recipe database, or code generator is selected by the current repository/design evidence. Recipe records and saved links currently use `shared_preferences` as a small local prototype store; photo files live in app documents storage. Revisit this choice before production-scale recipe data or backup/restore.

## 3. Proposed folder structure

Create folders as features are implemented; do not generate all of them in advance. Current features include `launch/`, `welcome/`, and `cookbook/`. Cookbook now owns its screens/widgets, saved-link application state, and local URL adapter; later feature folders below are examples, not existing code.

```text
lib/
├── main.dart                         # ProviderScope and app startup only
├── app/
│   ├── crave_app.dart                # MaterialApp composition and global config
│   ├── router/
│   │   ├── app_router.dart           # Central route construction and route names
│   │   └── route_names.dart          # Named route constants/typed route helpers
│   └── providers/
│       └── app_providers.dart        # Only genuinely app-wide dependencies
├── core/
│   ├── theme/                        # Existing design foundation
│   ├── errors/                       # Shared error/result types when justified
│   ├── platform/                     # Platform adapters when introduced
│   └── presentation/
│       └── widgets/                  # Feature-neutral shared widgets only
└── features/
    ├── launch/
    │   └── presentation/
    │       ├── screens/launch_screen.dart
    │       └── widgets/crave_logo_mark.dart
    ├── welcome/
    │   └── presentation/
    │       ├── screens/welcome_screen.dart
    │       └── widgets/welcome_benefit_row.dart
    ├── cookbook/
    │   ├── presentation/
    │   │   ├── screens/
    │   │   │   ├── cookbook_home_screen.dart
    │   │   │   └── paste_link_screen.dart
    │   │   └── widgets/
    │   │       ├── add_recipe_method_row.dart
    │   │       ├── add_recipe_sheet.dart
    │   │       ├── empty_cookbook_actions.dart
    │   │       └── empty_cookbook_illustration.dart
    │   ├── application/
    │   │   └── saved_links_controller.dart
    │   └── data/
    │       └── local_saved_link_store.dart
    ├── recipe_editor/
    ├── recipe_import/
    ├── recipe_details/
    ├── collections/
    ├── cooking/
    ├── shopping/
    └── profile/
```

Feature names are an initial grouping derived from the screens, not a requirement to create empty modules. Related screens can share a feature where ownership and lifecycle are coherent. Split a feature when it has a distinct workflow or data boundary, not simply because it has many screens.

## 4. Layers and dependency direction

### Presentation

Contains screens and custom widgets. It reads provider state, renders loading/data/error/empty states, forwards user intent to provider notifiers, and requests navigation through the router. It must not access a database, file system, network client, or platform plugin directly. It must not contain recipe parsing, scaling, restore, or other business rules.

### Application/state

Contains Riverpod providers/notifiers that coordinate a user workflow: load or mutate state, call a repository/use-case boundary, expose immutable view state, and handle async transitions. A notifier may coordinate calls but should not become a screen-sized service. Providers live in the owning feature's `application/` directory; app-wide providers are reserved for shared dependencies with genuinely global lifetime.

### Domain (only where justified)

Contains pure Dart types and rules that matter independently of widgets or storage. Examples that may justify a domain layer include ingredient scaling/conversion, duplicate resolution, or recipe validation once their requirements are agreed. Do not create interfaces and entity/use-case files for trivial one-step behavior without a testability or reuse reason.

### Data (only where justified)

Implements data access and platform integration behind feature-owned repository/adapters. A repository provides a stable boundary to local persistence, files, network fetching, or plugins. Keep serialization, migrations, and plugin-specific types in this layer. The saved URL list uses `SharedPreferencesAsync` as a narrow local store; the full recipe database and link extraction vendor remain open until their PRD questions are answered.

### Shared core

Holds app-wide tokens, low-level utilities, errors, and presentation widgets that are genuinely reusable across features. `core` must not depend on feature modules. A widget used by one feature stays in that feature, even if a later extraction becomes appropriate.

Allowed dependency direction:

```text
app -> features -> core
feature presentation -> feature application -> feature domain
feature data -> feature domain (implements the agreed boundary)
```

Presentation does not import data implementations. Features do not import other feature internals; cross-feature requests go through an agreed public provider/API or app-level composition. Avoid circular dependencies.

## 5. Riverpod rules

### Provider responsibilities and location

- Providers expose dependencies, read-only derived state, or feature workflow state.
- Notifiers own state transitions and user-intent methods. They do not render widgets.
- Provider declarations belong to the feature/application layer unless they are true app-wide configuration/dependencies.
- Widgets use `ConsumerWidget`/`ConsumerStatefulWidget` (one class per file) or a narrowly scoped `Consumer` where appropriate.
- A provider is not automatically global simply because Riverpod makes it accessible. Choose lifecycle/auto-dispose behavior based on the owning route and persistence needs.
- Keep widget-local transient state (for example, focus or a one-off animation controller) local when it is not shared or part of a durable workflow.

### Naming

- `recipeListProvider`, `recipeByIdProvider`, `recipeEditorProvider`, `recipeImportControllerProvider`.
- Notifier classes use role names such as `RecipeEditorController` or `RecipeImportNotifier`.
- State classes use a feature-qualified name such as `RecipeEditorState`.
- Avoid generic names like `dataProvider`, `managerProvider`, or `globalProvider`.

### Async state and errors

- Use `AsyncValue<T>` for asynchronous loading/data/error states where the provider's value is naturally async.
- Render loading, error/retry, empty, and success/data states explicitly. Do not silently map errors to empty data.
- Use `AsyncValue.when` or explicit `isLoading`/`hasError` branches when the UI needs distinct states. Keep error messages user-safe and actionable; log diagnostics only through an approved logging mechanism if one is later selected.
- Keep form validation errors in form/editor state and transport/system failures in async operation state; do not overload a single string field.
- Model multi-step import and editing progress explicitly when cancellation, retry, or partial results are part of the flow.
- Guard against stale async responses and duplicate submissions when the workflow can race.

### Dependency injection and testing

- Expose repositories, clients, and platform adapters through provider overrides rather than constructing them inside screens/notifiers.
- Inject dependencies into provider constructors/build methods using Riverpod's supported patterns.
- In tests, use `ProviderContainer` or `ProviderScope` overrides with deterministic fakes. Test the provider's state transitions and error paths independently of widget rendering.
- Add widget tests for visible loading/error/empty/success states and key user interactions.
- Do not add code generation by default. Use Riverpod generator only when provider declarations become repetitive or generated family/annotation support materially improves correctness; generated files and build_runner then become an explicit project decision.

### Avoiding global state

Keep recipe editor drafts, search query, collection selection, and import progress scoped to the feature/route unless product requirements say they must survive route/process loss. Persisted cookbook data belongs behind a repository, not inside a permanent global provider. Use app-level providers for stable dependencies such as a repository instance only after one is selected.

## 6. Routing and app composition

`main.dart` wraps the app in `ProviderScope` and runs the root app. `CraveApp` owns `MaterialApp`, themes, and the central route configuration. `AppRouter` registers Launch, Welcome, the main four-tab shell, Paste a link, Search, Collections, collection details, Saved links, and recipe details. Launch waits one second then replaces itself with Welcome. Welcome's Get started action pushes the main shell.

`AppNavigationShell` provides a four-slot `IndexedStack` for Cookbook, Collections, Shopping, and Profile. Collections is connected; Shopping and Profile still show placeholder content. Exact route transitions/back-stack policy remain product decisions and must be validated against the design.

Recipe capture supports local entry, clipboard parsing, camera/image-picker input, on-device text recognition (Apple Vision on iOS and bundled ML Kit on Android), and recipe-page import from Schema.org JSON-LD or parseable YouTube descriptions. Page HTML is fetched online; extracted recipe records are saved locally. Unsupported pages can still be saved as links. The HTTP/HTML implementation is best-effort and will fail on sites that block direct requests or omit structured recipe data. `savedLinksProvider` remains backed by `LocalSavedLinkStore` and `SharedPreferencesAsync`. Recipe duration, yield, and category are optional; the app does not invent them when they are absent. Manual recipes also persist per-step timer minutes.

Do not navigate by constructing another `MaterialApp`, embedding route tables in feature screens, or passing callbacks through many unrelated layers. A screen can accept a direct callback for a local component interaction; cross-screen navigation belongs at the screen/router boundary.

## 7. Shared component policy

- Prefer Flutter primitives and the existing theme when they reproduce the design.
- A custom shared widget belongs under `lib/core/presentation/widgets/` only after it is used by multiple features and its behavior/style is feature-neutral.
- A widget used only by Cookbook belongs under `features/cookbook/presentation/widgets/`, even when used on multiple Cookbook screens.
- Shared components receive data and callbacks, not feature repositories or providers, unless the component itself is explicitly a feature component.
- Every custom widget class has one dedicated Dart file. See the mandatory rule in [CODING_STANDARDS.md](CODING_STANDARDS.md).

## 8. Dependency management

Current direct dependencies include Flutter SDK, `cupertino_icons`, `flutter_riverpod`, `shared_preferences`, `image_picker`, `path_provider`, `http`, `html`, and `url_launcher`; dev dependencies are `flutter_test` and `flutter_lints`. `flutter_riverpod` provides the app-level `ProviderScope` and is the only state-management package. iOS Vision and Android's bundled ML Kit SDK provide on-device OCR.

Every new package must have a written purpose, compatibility check, maintenance/security review, and test strategy. Prefer platform APIs already available through Flutter where sufficient. Pin/constraint versions consistently with `pubspec.yaml`; do not run broad upgrades as incidental work.

## 9. Error and operation policy

Each feature owns translation from technical failures to user-facing states. Preserve the underlying cause for tests/debugging without showing raw exceptions. Actions with irreversible impact (permanent delete, restore overwrite, or replacing recipe content) need an explicit confirmation/undo policy based on product decisions. For operations shown in the reference, provide visible progress, cancel/retry when depicted, and retain recoverable input.

Do not add a cross-cutting Result/Either framework until at least two real boundaries demonstrate that it reduces complexity. Do not swallow exceptions or show success before the operation completes.

## 10. Testing strategy

Test in layers as code appears:

1. **Unit tests:** pure domain rules (ingredient scaling, recipe validation, duplicate decisions) and transformations.
2. **Provider tests:** async state transitions, success/error/cancel/retry, and repository interactions using fakes.
3. **Widget tests:** critical screen rendering, interactions, accessibility labels, and light/dark themes.
4. **Integration/manual verification:** capture/import, permissions, timers/background behavior, file backup/restore, share/print, and routing on actual supported platforms.
5. **Visual verification:** follow the screen workflow in [SCREEN_IMPLEMENTATION.md](SCREEN_IMPLEMENTATION.md); test at the design reference size and other supported sizes.

Do not mock framework behavior unnecessarily. Test observable outcomes rather than private implementation. Keep tests deterministic and do not depend on live recipe sites, notification timing, or real user files.

## 11. Architecture decisions still open

The PRD's data and platform questions remain intentionally unresolved: local persistence engine and schema, backup/export format, link extraction path, OCR/text parser, network abstraction, supported platforms, notification implementation, and router package need evidence and explicit decisions. The initial architecture creates seams for these without selecting vendors prematurely.

