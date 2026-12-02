# Crave — Coding Standards

These standards apply to all Dart code. Architecture and feature boundaries are defined in [ARCHITECTURE.md](ARCHITECTURE.md); visual values are defined in [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md).

## 1. Non-negotiable widget file rule

> **Every custom widget class must have its own dedicated Dart file. One widget class per file.**

This applies to every `StatelessWidget`, `StatefulWidget`, `ConsumerWidget`, `ConsumerStatefulWidget`, and other custom widget class, including screens, one-use screen components, cards, buttons, input controls, dialog/sheet content, and tiny local UI components.

- Never place multiple custom widget classes in one Dart file.
- Never put supporting widget classes at the bottom of a screen file.
- Never use an underscore-prefixed widget as a workaround. Imported widgets must be public because Dart privacy is library-scoped.
- Never use `part`/`part of` to bypass this rule.
- A Dart file may contain non-widget enums, state/value types, provider declarations, constants, extension methods, or pure functions when their cohesion warrants it. Avoid unrelated declarations and keep types small.
- This rule does **not** require a separate file for each Flutter framework widget instance (`Padding`, `Text`, `Container`, etc.). Extract a custom widget only when it forms a meaningful reusable/semantic unit, but once created its class gets one file.

Example:

```text
features/cookbook/presentation/
├── screens/
│   └── cookbook_screen.dart       # CookbookScreen only
└── widgets/
    ├── cookbook_header.dart       # CookbookHeader only
    └── featured_recipe_card.dart  # FeaturedRecipeCard only
```

```dart
// cookbook_screen.dart
class CookbookScreen extends ConsumerWidget { /* ... */ }

// featured_recipe_card.dart
class FeaturedRecipeCard extends StatelessWidget { /* ... */ }
```

## 2. Naming and files

- Dart files and directories use `snake_case.dart` / `snake_case`.
- Types use `UpperCamelCase`; methods, fields, variables, providers, and enum values use `lowerCamelCase`.
- Constants use `lowerCamelCase` unless generated or conventional API naming requires otherwise.
- Screen files end in `_screen.dart` and expose a public `PascalCaseScreen` widget.
- Widget files use a descriptive role (for example, `recipe_summary_card.dart`) and expose the matching public class (`RecipeSummaryCard`).
- Providers end in `Provider`; controllers/notifiers describe the feature/action (`RecipeImportController`). State types end in `State` when useful.
- Avoid generic names (`CommonWidget`, `Helper`, `Manager`, `DataModel`) and names based on visual implementation details instead of meaning.
- Keep files focused and readable. If a screen is difficult to scan, split its custom widgets into separate files rather than making one large screen file.

## 3. Imports

- Use package imports for cross-feature/public imports and Flutter SDK imports.
- Use relative imports within a feature when that is the established local convention; stay consistent in the touched subtree.
- Import only what is used. Sort imports with `dart format` conventions: Dart/Flutter, packages, project imports.
- Import public widgets from their dedicated file; do not rely on part files or private declarations.
- Avoid importing another feature's implementation detail. Depend on its documented public interface or coordinate at app composition.

## 4. Widget composition and behavior

- Screens compose layout and connect view state to the UI. Keep domain rules, persistence, parsing, scaling, and asynchronous orchestration outside presentation widgets.
- Extract a widget when it has a meaningful semantic role, repeated presentation, its own interaction/accessibility contract, or improves screen readability. Do not create files for every ordinary `Padding`, `Text`, or `Container` usage.
- Do not create a reusable abstraction solely to reduce line count. Reuse requires a stable shared purpose and API.
- Prefer `const` constructors/children where possible and immutable widget configuration.
- Pass callbacks/data down to presentation components. Do not pass repositories into widgets.
- Keep one widget class per file even when a component is local to one screen; public visibility is required for imports.
- Dispose controllers, focus nodes, subscriptions, and animation resources in the owning lifecycle.

## 5. Riverpod

- Use `flutter_riverpod` only; do not mix legacy Provider APIs or add BLoC.
- Providers belong to `features/<feature>/application/` or to `app/providers/` only when the dependency is truly app-wide.
- Widgets watch values with `ref.watch`, read for event-triggered actions with `ref.read`, and use `ref.listen` for one-off side effects such as a snackbar/navigation response. Do not put side effects in `build`.
- Keep provider declarations and notifiers focused on one state/workflow boundary.
- Name providers for their value or action (`recipeSearchProvider`, `recipeImportControllerProvider`); avoid generic global providers.
- Prefer immutable state. Derive view values rather than storing duplicate state.
- Model asynchronous operations as `AsyncValue` or a clear feature state; render loading/error/data/empty outcomes intentionally. Never turn a failure into an empty success silently.
- Use auto-dispose or keep-alive intentionally based on workflow lifetime and persistence. Do not retain screen draft state globally without a requirement.
- Use provider overrides/fakes for tests. Code generation is optional and should be introduced only for a clear maintainability/correctness benefit.

## 6. Null safety and error handling

- Keep sound null safety; do not add `!` without a locally demonstrated invariant.
- Validate external/plugin/file/URL input at boundaries.
- Catch only errors a layer can handle. Preserve diagnostic causes for tests/logging, but expose safe, actionable UI state.
- Do not swallow exceptions, show raw stack traces to users, or report an operation successful before it completes.
- Preserve recoverable user input when an import, save, restore, or export fails.
- Use explicit result/state types when an operation has meaningful alternatives; avoid premature generic error frameworks.

## 7. Design system and accessibility

- Read `DESIGN_SYSTEM.md` and use the existing theme files for app-wide colors, typography, spacing, dimensions, and radii.
- Do not introduce visual literals for recurring values. A screen-specific literal must be justified by the exact HTML screen and should become a token if reused.
- Use semantic labels for icon-only buttons; expose selected, checked, expanded, and progress states to assistive technology.
- Preserve text scaling and keyboard access; do not use color as the only state cue.
- Use the exact reference font assets when bundled. Never claim a fallback font is visually equivalent without approval.

## 8. Testing, formatting, linting, documentation

- Format Dart files with `dart format`.
- Run `flutter analyze` after implementation changes and resolve introduced diagnostics.
- Add unit tests for domain rules, provider tests for state transitions, widget tests for user-visible behavior, and integration/manual tests for platform services.
- Tests should cover success, loading, empty, failure, and retry/cancel behavior when applicable.
- Document non-obvious domain decisions and platform constraints; do not narrate obvious code line-by-line.
- Update PRD/architecture/design/screen documentation when an approved product or architecture decision changes it.
- `test/widget_test.dart` covers the Launch-to-Welcome transition, Welcome content/callback, the Cookbook empty state, Add recipe sheet, URL validation, and saving a link through an overridden store. Passing tests do not establish visual verification against the HTML reference. The scan, photo, text, manual, conversion, and tab destinations remain unimplemented.

## 9. Dependencies

- Add the smallest package set that solves an approved, evidenced need.
- Record why a package is needed, platform coverage, maintenance/security considerations, and test approach in the change review.
- Riverpod is the approved state-management choice. `flutter_riverpod` is installed and ready for feature implementation through the app-level `ProviderScope`. Use it for feature state; do not add `provider`, BLoC, or a second state framework.
- Do not check in generated files or adopt generators without agreeing on the workflow and CI/build requirements.
- Avoid broad dependency upgrades mixed with feature work.

