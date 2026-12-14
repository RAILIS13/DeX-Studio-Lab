# Mobile Inline 1.2 — validation

The generated upstream bundle was parsed and compiled using the official Luau CLI. The installer was applied, restored and reapplied against the original archive. Six upstream files (Properties, Console, ModelViewer, SaveInstance, header and build script) were verified byte-for-byte unchanged. Static checks confirmed Source Lab and its old entry point are absent, the source-string adapter is invoked in the original viewer, and the language and gesture modules are embedded.

Synthetic test results:

| Suite | Passed |
| --- | ---: |
| Semantic | 33 |
| Behavioral equivalence | 12 |
| Regression | 24 |
| V6 typed/project cases | 606 |
| API catalogue | 1025 |
| Batches | 200 |
| Gesture state/displacement | 1095 |
| Simulated touch signals | 7 |
| Hold/scroll mode timing | 1001 |
| Language checks | 5 |
| Inline adapter and generated equivalence | 303 |
| Total | 4311 |

The screenshot-shaped test uses a synthetic source fragment with `v_u_1`, `v_u_6`, and `-- name: UpdateEditor`. The resulting output compiles and 27 token edits are verified; no user game code is executed. The 300 generated programs compare execution results in the Luau CLI. These are not tests of real Roblox instances or of the Delta environment. No physical device, live game, FPS, full gesture integration or network availability was tested. Publishing shell script passed `bash -n`, but no GitHub account was used.


## 1.3 targeted regression

See COPY-LOCALIZATION.md for the new test results and limitations. The preceding 1.2 results are historical.
