---
name: feature-slice-from-spec
description: Build one StudyBuddy feature slice (domain, data, presentation, DI, route, tests) from its spec in docs/specs/ using tests-first and the Lite Clean + Cubit layout. Use when asked to implement a spec or a feature such as subjects, notes or AI study tools.
---

# Feature slice from a spec

Procedure to implement a feature end to end. Layer rules are in `.agents/rules/architecture.md`, Cubit rules in `.agents/rules/state-management.md`, Firebase rules in `.agents/rules/firebase.md`.

## Steps
1. **Read the contract.** Open the spec, `docs/architecture.md` and `docs/product/overview.md`. If there is no approved spec, stop and propose one from `docs/specs/_template.md`.
2. **Plan.** Write the file list per layer (domain, data, presentation, core). List the acceptance criteria you will cover. **Wait for approval** before writing code.
3. **Domain first.** Entities (`Equatable`), repository `abstract interface class`, one use case per user action, validators in pure Dart.
4. **Tests first** for use cases, validators and Cubits (`mocktail` for the repository, `bloc_test` for Cubits). Run them and confirm they fail for the right reason.
5. **Implement** use cases and Cubits until green.
6. **Data layer.** Model (`fromMap`, `toMap`, `toEntity`) and the repository implementation. Catch Firebase exceptions and throw a `Failure` with a user-safe message.
7. **Presentation.** Page, widgets, Cubit states. Port visuals with the `stitch-screen-to-flutter` skill when a Stitch screen exists.
8. **Wire.** Register repository, use cases and Cubit in `core/di/injection.dart`; add routes to `core/router/app_router.dart`.
9. **Verify.** `dart format .`, `flutter analyze` (0 issues), `flutter test` (green).
10. **Report.** What changed, which acceptance criteria are met (tick them in the spec) and which need a real Firebase connection to confirm.

## Never
Add a package, change the data model or touch Firestore rules without asking first (see `AGENTS.md` § 6).
