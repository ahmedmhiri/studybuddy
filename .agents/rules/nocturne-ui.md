---
trigger: glob
globs: "lib/**/presentation/**/*.dart"
description: "UI constraints for the Nocturne Notebook (Dark Ink) design system used by every StudyBuddy screen"
---

# Rule — Nocturne Notebook UI

Source of truth: the Stitch export `design/stitch_studybuddy_mobile_learning_app/nocturne_notebook/DESIGN.md`. Tokens are already in `lib/core/theme/app_theme.dart`.

## Constraints

- **Colors come from the theme.** Use `Theme.of(context).colorScheme` or `AppColors`. No `Color(0x...)` literals and no `Colors.red`-style constants inside pages or widgets.
- **Dark only.** The app is dark mode (`ThemeMode.dark`). Never add a light theme or `Brightness` branches.
- **Type.** Headlines and titles use the serif family (`AppTheme.serifFamily`); inputs, buttons, lists and metadata use the sans family. Uppercase letter-spaced text is for small labels only.
- **Shape.** Cards and sheets use an 8 px radius, inputs 8 px, primary buttons 12 px, chips and tabs fully rounded. No sharp drop shadows: separate layers with surface tone and a faint 1 px outline.
- **Spacing.** Multiples of 4 (4, 8, 12, 16, 24, 32). Page margin 16 on mobile. Content width capped (about 440) so web and tablet stay readable.
- **Primary action.** One coral `FilledButton` per screen. Everything else is a text or outlined button.
- **Touch targets** at least 48 × 48 and every icon-only button has a `tooltip`.
- **Every screen shows four states:** loading, empty, error (with retry), success.
- **Only what the specs list.** If a Stitch screen shows something no spec mentions (social sign-in, extra tabs), leave it out and say so in the report.
