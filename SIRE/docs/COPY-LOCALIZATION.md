# Mobile Inline 1.3

- CopyBatches plans consecutive, exact byte ranges of the text returned by the existing editor. Default limits: 200 newline characters or 12,000 bytes. A line over the byte limit may be split at a UTF-8 boundary, marked `*` in the tab. No inserted headers or separators.
- CopyTabs automatically adds a scrollable numbered row inside Notepad for large scripts. Tap tabs in order. The original Copy action is retained for small scripts. Clipboard callback is the existing one; no new source access is added. If the editor changes, the old plan is discarded on next copy action. The editor's existing tab/line formatting is unchanged.
- LanguageCatalog and ObjectVocabulary provide English fallback, PT and ES. Only visible strings are localized. Root game children (including services) retain names; nested recognized labels are translated. Unknown names, custom attributes, original paths, API names, enum values, editable code and log content are preserved. Context menus refresh when next opened. Some dynamic or uncommon labels remain untranslated.
- Use only source you own or have permission to inspect.

Validation in the official Luau CLI: 2,044 copy partition cases, 14 language scenarios plus 282 catalog entries, 303 inline adapter checks, 1,001 timing cases, 1,095 gesture cases. The patched original out.lua compiled successfully. Actual Roblox GUI, Android clipboard and Delta behavior were not tested. The exact original ZIP is required by the checksum-guarded patch installer.
