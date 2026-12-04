---
name: stitch-screen-to-flutter
description: Turn one exported Google Stitch screen (code.html + screen.png) into a Flutter page that uses the project theme. Use when asked to implement, port or "build" a screen from the Stitch design in design/.
---

# Stitch screen → Flutter page

Procedure for porting one screen. Constraints (colors, radius, spacing) live in `.agents/rules/nocturne-ui.md`; follow them, do not restate them here.

## Inputs
- `design/stitch_studybuddy_mobile_learning_app/<n>_<name>_dark_ink/screen.png` (the target)
- `.../code.html` (Tailwind markup: read the structure, copy no CSS)
- `.../nocturne_notebook/DESIGN.md` (tokens)
- The feature spec in `docs/specs/` that owns the screen

## Steps
1. **Match the spec.** List what the spec says the screen contains. Mark each element in the screenshot as *in spec* or *not in spec*. Skip the second group.
2. **Read the screenshot, then the HTML** for hierarchy only: sections, order, labels, icons (Material Symbols names map to `Icons.*_outlined`).
3. **Map tokens.** Every Tailwind color name (`surface-container-high`, `primary-container`, …) already exists in `AppColors` / `ColorScheme`. If one is missing, add it to `app_theme.dart` once, never inline.
4. **Split widgets** before writing: one page, plus a widget for each block that would pass about 60 lines. Shared pieces go in the feature's `presentation/widgets/`.
5. **Bind to a Cubit.** The page reads state with `BlocBuilder` and sends actions to the Cubit. No logic in the widget. Create the 4 states (loading, empty, error, success).
6. **Add the route** in `core/router/app_router.dart` (paths from `docs/product/features.md`).
7. **Test.** One widget test per non-trivial state (at least loading and error).
8. **Verify:** `dart format .`, `flutter analyze` (0 issues), `flutter test`. Compare the running page to `screen.png` at 390 px width and list any visible difference.

## Output
Files changed, which screenshot elements were skipped (and why), and the analyze/test result.
