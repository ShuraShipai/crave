# Crave — Project Guidelines

These six documents form Crave's development contract. Read the relevant sections before changing product behavior, architecture, UI, or project tooling. When they conflict, follow this authority order:

1. Explicit product-owner direction for the current task.
2. The 57-screen HTML reference for visual decisions and its evidenced copy/interactions.
3. [PRD.md](PRD.md) for product requirements and known uncertainties.
4. [ARCHITECTURE.md](ARCHITECTURE.md) for dependency boundaries and Riverpod/routing decisions.
5. [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) for token and component rules.
6. [SCREEN_IMPLEMENTATION.md](SCREEN_IMPLEMENTATION.md) and [CODING_STANDARDS.md](CODING_STANDARDS.md) for execution and code conventions.

If an instruction cannot be reconciled, record the conflict and ask for a product/architecture decision instead of silently choosing new behavior.

## Product and design authority

- The HTML at `~/Projects/design_all/crave/crave_design/Crave iOS design, 57 screens.html` is the visual source of truth. Do not edit or replace it as part of app work.
- Implement only features, content, and states supported by the reference or later explicit product decisions. Label assumptions and open questions; do not invent backend behavior or product features.
- The iOS canvas is the only confirmed product platform. Existing Flutter runners for other platforms do not imply support.
- The six files in `lib/core/theme/` are the central Flutter token/theme source. Read the corresponding HTML screen when adding a screen-specific treatment.
- The reference imports Fraunces, DM Sans, and Caveat remotely, but the repository currently has no bundled font files. Do not silently substitute fonts; resolve font asset sourcing before claiming fidelity.

## Technology and architecture authority

- Use Flutter and null-safe Dart.
- Use Riverpod via `flutter_riverpod` as the sole state-management approach. It is installed and ready for feature implementation; `ProviderScope` wraps the application, and feature providers belong with the feature that owns their state. Do not mix Provider or BLoC.
- Use feature-first organization and keep presentation, state/application coordination, domain rules, and data/platform access separated as defined in [ARCHITECTURE.md](ARCHITECTURE.md).
- Route through one central app router boundary. Do not add a route package without a documented need/decision.
- Add architecture folders only as actual features are started; do not create empty feature trees in advance.
- Keep widgets free of business logic, storage/network/plugin access, and unrelated feature dependencies.

## Mandatory widget separation

**Every custom widget class has its own dedicated Dart file. One custom widget class per file, always.** This includes screens, single-use and screen-specific components, cards, controls, form parts, dialog and sheet content, and small widgets. Imported widgets must be public Dart declarations. Do not put multiple widget classes in a file, append helper widgets to screen files, use private widget classes to avoid files, or use `part`/`part of` for this purpose.

Do not create a file for each ordinary Flutter widget instance. See [CODING_STANDARDS.md](CODING_STANDARDS.md) for the extraction and naming rule.

## Development workflow

1. Inspect the current project structure and relevant implementation before editing.
2. Read the relevant sections of these docs and inspect the exact HTML screen/flow.
3. Define the smallest complete vertical slice and its acceptance criteria.
4. Resolve blocking product decisions or state a bounded assumption; do not invent hidden requirements.
5. Implement one screen/flow at a time. Do not generate all 57 screens in a single oversized task.
6. Keep custom widgets in their own files and reuse only established components with matching behavior.
7. Use centralized design tokens and the central router/provider boundaries.
8. Run formatting, analysis, relevant tests, and app/device verification appropriate to the change.
9. Compare visual output with the reference and record unresolved deviations.
10. Update relevant documentation and screen progress only when decisions or verification actually change.

Before implementing a new feature, inspect `PRD.md`, `ARCHITECTURE.md`, `DESIGN_SYSTEM.md`, `SCREEN_IMPLEMENTATION.md`, the matching HTML section, and existing code that the feature touches.

## Dependencies and generated code

- Do not add dependencies casually. Explain the concrete requirement and check platform coverage, maintenance, security, and test implications.
- `flutter_riverpod` is installed and ready for feature implementation through the application-level `ProviderScope`; do not add a second state-management package.
- Do not add backend SDKs, persistence packages, OCR/extraction vendors, router packages, analytics, or code-generation tooling until requirements and tradeoffs are explicit.
- The approved local URL-only Save link action uses `shared_preferences` through the Cookbook data adapter. Keep it limited to URLs; it is not the selected store for recipe records.
- Riverpod code generation is optional, never mandatory for every provider.
- Do not run broad package upgrades as incidental cleanup.

## Testing and quality

- Add tests with implementation work: pure logic, provider transitions, screen interactions/states, and platform integration as appropriate.
- Run `dart format`, `flutter analyze`, and relevant tests. For native/platform features, verify on the target platform and document any unavailable device/tooling.
- Test negative paths as well as success: empty data, loading, import failure, permissions denied, offline, cancellation, and restore/delete edge cases where relevant.
- Include accessibility checks and visual comparison with the HTML; a passing compile alone does not verify a screen.
- Existing test files may be starter templates. Inspect their assertions and update them as part of the change that makes them stale; do not preserve demo expectations as application requirements.

## Git and review conventions

- Do not change Git configuration, rewrite shared history, or commit/push unless explicitly requested.
- Keep changes focused and reviewable. Separate unrelated refactors from screen work.
- Use imperative, specific commit subjects when commits are requested (for example, `Add recipe search empty state`). Group commits by coherent behavior, not by arbitrary file type.
- In change summaries, list behavior, files, verification, assumptions, and known gaps. Do not claim unverified visual parity or platform support.

## Prohibited shortcuts

- Do not implement placeholder UI for all 57 screens or one monolithic app/screen widget.
- Do not hardcode repeated colors, typography, spacing, radii, or dimensions outside theme tokens.
- Do not put business rules or async data access in presentation widgets.
- Do not duplicate provider state in local widget state without a lifecycle reason.
- Do not swallow errors, replace failures with empty success, or fake successful persistence/import.
- Do not request permissions without the explanatory context shown in the product design.
- Do not claim data is local/private, encrypted, backed up, or processed on-device unless implementation supports the claim.
- Do not add speculative product features, services, schemas, screens, routes, or dependencies.
- Do not mark a screen verified until the visual and functional checklist is complete.

## Existing project state to remember

The current repository contains Flutter platform scaffolding, Launch and Welcome screens, the Cookbook empty state, an Add recipe sheet, a Paste a link screen with URL validation and local URL saving, registered `/`, `/welcome`, `/cookbook`, and `/cookbook/paste-link` routes, an unmounted four-destination navigation shell, the global theme, Riverpod, and `shared_preferences`. Link saving is the only persisted feature; there is no link importer or recipe store. Scan, photo, text, manual, conversion, and tab destinations are not implemented. Widget tests cover the current entry path; visual comparison against the design reference remains outstanding. Recheck these facts as the project evolves.
'

