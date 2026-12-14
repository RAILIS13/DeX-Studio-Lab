# DeX original + SIRE V6 — Rename workspace integration

This package is a reversible patch, not a replacement Dex distribution. It targets the exact `DeX-Explorer-main (1).zip` originally supplied. It adds a button to the original Notepad / ScriptViewer, which opens a separate manual-source analysis workspace using the original Lib.Window and Lib.CodeFrame. The source workspace does not read the selected script, retrieve protected data, execute the input, or transmit it. The original upstream project is not bundled. Existing upstream behavior, including its external integrations, is not audited or endorsed by this patch.

## Apply in Termux

```sh
pkg install python unzip -y
termux-setup-storage
cd ~/storage/downloads
unzip -o 'DeX-Explorer-main (1).zip' -d ~/dex-original-sire
unzip -o DeX-Rename-Integration.zip -d ~/dex-original-sire
cd ~/dex-original-sire
python DeX-Rename-Integration/apply.py DeX-Explorer-main
cd DeX-Explorer-main
python build.py
```

The original builder creates `out.lua`. The patch is designed for the original file layout; it refuses unknown hashes and saves an exact backup in `.sire-backup`. The output is a local build, not a validated executor release. Use only in an environment where you are authorized to work with the source.

## Restore

From `~/dex-original-sire`:

```sh
python DeX-Rename-Integration/apply.py DeX-Explorer-main --restore
cd DeX-Explorer-main
python build.py
```

## Interface

Open original Notepad, then `Rename`. The original bottom controls remain and have larger 32 px touch targets. The new window contains Source, Suggestions, Preview, Batches, Learning, Project. Source is a native paste-friendly editor. Suggestions list binding IDs and evidence. Preview holds exact output, with an optional highlighted view via the original CodeFrame (40 KB cap because the original editor transforms tabs). Use in Source changes only the analysis workspace; Undo restores a previous text. Learning is in-memory and explicit review is required. Batch joining preserves chunk order and content. Project expects JSON with explicit import mappings; it does not execute require. Example:

```json
[{"id":"Inventory","source":"local M={}; function M.fetch() return obj.Health end; return M"},{"id":"Client","source":"local inventory=require(\"./Inventory\"); local v1=inventory.fetch(); print(v1)","imports":{"./Inventory":"Inventory"}}]
```

The engine and API catalog are from the supplied V1.5.2 bundle. The engine is loaded lazily when the new window opens. Existing DeX modules are not rewritten, including original Explorer, Properties, Console, ModelViewer, Lib, SaveInstance, header and main. No new extraction, privileged API or decompiler integration is added. No network code is added to the Rename workspace; HttpService is used only to decode pasted JSON. Project analysis is synchronous in a deferred callback and may still pause on large projects. The exact preview is always sourced from the verified analyzer output; highlighted rendering is for display only. Mobile keyboard and viewport behavior require device testing.

## Validation

- Official Luau CLI compiled the standalone analyzer, integration addon, patched ScriptViewer and complete original build on a temporary copy.
- The original archive files were compared byte-for-byte: only modules/ScriptViewer.lua changed.
- Restore and reapply tested.
- 1900 existing engine tests passed (33 semantic, 12 behavioral, 24 regression, 606 V6, 1025 API, 200 batches).
- One additional mock UI scenario passed with mount, analyze, highlight, apply, undo, teach/review, batch joining, project navigation. This is a test-double simulation, not a Roblox client.
- No Delta, live Roblox, actual touch, FPS, network integrations or original extraction features tested. The patch is not a guarantee of runtime compatibility or bug-free operation.

Licenses for the upstream base and API catalog are included. The patch does not include the original upstream files. See `docs` for test logs.
