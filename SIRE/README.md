# DeX Original — Mobile Inline 1.4

## 1.4 visual refresh

- Replaces auto-scaled Notepad action labels with fixed-size type, so long labels do not balloon to fill the toolbar.
- Gives toolbar and bottom actions compact spacing, rounded surfaces and one consistent slate / turquoise palette.
- Reworks the startup card with a branded header, clearer progress track and a separated feature summary.
- Keeps the existing editor, actions, and upstream interfaces; no new executor APIs or client inspection functions are added.

Reversible patch for the exact original archive `DeX-Explorer-main (1).zip` supplied by the user. Original UI, module structure and editor are retained. The patch updates `main.lua`, `Lib.lua`, `Explorer.lua`, `ScriptViewer.lua`, `Properties.lua`, `ModelViewer.lua` and `SaveInstance.lua`. The Source Lab window and its button are removed. The existing source viewer passes its already-produced source string to a local SIRE text transformer before rendering it. It adds no extraction API, permission escalation, or bytecode access, and does not execute source during analysis. Use only code you own or have permission to inspect. Upstream code and external dependencies are not audited.

## Mobile

- Tap selects. A swipe that starts moving before the 0.45 s hold threshold scrolls. Hold a row for 0.45 s and then move to initiate the original drag operation. Hold without movement opens the existing context menu when released. Row identity and the owning input are checked. A cancelled touch does not commit a drop.
- Explorer row height increases from 20 to 28 px on touch devices. Scroll calculations and visible row counts use that same value. Existing desktop row size is unchanged.
- Notepad has larger toolbar controls, a responsive initial size and a compact analysis status line. A new request or clear action invalidates earlier analyses. The editor, syntax coloring and line numbers are the original Dex components.
- Shared window chrome is opaque on touch, with a dark-blue palette; title-bar dragging tracks the same finger. This is not a redesign of every control or context menu.
- Startup card lists English change notes and reports progress in the console. Menu footer cycles EN, PT, ES; window titles, main app labels, registered context-menu items, known controls, property labels and recognized child names are translated. Unknown/custom labels and some dynamic text remain in English; actual services, identifiers, paths and property values are untouched. Uses existing settings persistence when available.

## Copy large scripts

The Notepad automatically shows a horizontal row of copy tabs when its existing text exceeds 200 lines or 12,000 bytes. Tap each numbered tab in order, pasting each part directly after the previous part without adding/removing characters or Markdown fences. Copy buttons use the existing clipboard callback only. Asterisks indicate an exceptionally long individual line was split at a UTF-8 boundary. The selected part is highlighted; switching source resets the tabs. If the editor text changes, the next copy action rebuilds the plan. Concatenating the pieces exactly reproduces the existing CodeFrame:GetText() result (not a guarantee of original pre-editor formatting). Clipboard/paste limits differ by app and device; copying is not verified on Android.

## Rename

Recognizes v1, v_u_1, u_1 and related generic spellings. SIRE uses declaration evidence, references, type knowledge and an exact same-line function-name annotation as a hint. Newline-split and length expressions have improved names. The source-string adapter cooperatively processes large files and only displays verified changes; unsupported syntax, conflicting evidence, errors, or size limits preserve the input. Names are inferred, not guaranteed original. The original parser limitations remain, including interpolated strings. The project-analysis and learning modules are retained in the SIRE sources; the separate UI for these is intentionally removed.

## Build and publish (Termux)

Keep this archive and the original ZIP in Download. Extract both into a new directory, then apply and compile:

```sh
pkg install python unzip git -y
cd ~/storage/downloads
work=$(mktemp -d "$HOME/dex-inline.XXXXXX")
unzip -q 'DeX-Explorer-main (1).zip' -d "$work"
unzip -q DeX-Mobile-Inline-1.3.zip -d "$work"
python "$work/DeX-Rename-Integration/apply.py" "$work/DeX-Explorer-main" && (cd "$work/DeX-Explorer-main" && python build.py)
cp "$work/DeX-Explorer-main/out.lua" ~/storage/downloads/out.lua
```

After verifying the output, run `bash "$work/DeX-Rename-Integration/publish-termux.sh" "$work/DeX-Explorer-main"` to update the user's existing repository. Uses a fresh clone, no force push, does not publish original backups. Review git status before confirming the push. You need valid GitHub credentials.

The installer refuses unknown upstream file hashes and supports `python apply.py PATH --restore`. Edit modular sources, not generated output.

## Editable modules

- `src/Integration/Viewer/AutomaticNames.luau`: pure local source-string transformation.
- `src/Integration/Input/TouchGesture.luau`: owned gestures and cleanup.
- `src/Integration/Input/GestureMode.luau`: hold-to-drag versus scroll classification.
- `src/Integration/Interface/StartupCard.luau`: startup progress and English changelog.
- `src/Integration/Interface/Language.luau`: display-only localization logic.
- `src/Integration/Interface/LanguageCatalog.luau`: UI dictionary.
- `src/Integration/Interface/ObjectVocabulary.luau`: child-name vocabulary.
- `src/Integration/Viewer/CopyBatches.luau`: exact byte ranges and limits.
- `src/Integration/Viewer/CopyTabs.luau`: inline numbered copy controls.
- `patches/localization.py`: UI label and property-display integration.
- `src/Analysis/`: SIRE semantic inference engine, parser, API data, project and feedback logic.
- `patches/`: independent patchers for editor, explorer, click routing, row layout, window, main interface, and script viewer.

## Validation

See `docs/VALIDATION.md` for results from the official Luau CLI. Roblox GUI behavior was not executed on a physical Android device. Gesture cases are simulations and the reparenting path is preserved from upstream rather than exercised in a live game. No runtime FPS, Delta compatibility or comprehensive upstream audit is claimed. The language option is partial.

References: https://create.roblox.com/docs/reference/engine/classes/InputObject ; https://create.roblox.com/docs/reference/engine/classes/GuiObject ; https://create.roblox.com/docs/production/publishing/adaptive-design ; https://create.roblox.com/docs/luau/scope . Original contributor credits remain in the original upstream license and information menu.
