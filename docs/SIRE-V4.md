# SIRE V4 — Stress & Learning

## Evidence from validation
The original V3 archive was reopened. A probe reproduced the hexadecimal token boundary problem: `0x1e+v1` could be recognized as one number, leaving the reference `v1` unedited while the analyzer claimed its reference graph was verified. The original and rewritten programs differed at runtime. This was an actual correctness defect, not just an undesirable name.

| Finding | Root cause | Correct handling | Regression |
|---|---|---|---|
| Hexadecimal addition/subtraction changed behavior | e/E inside a hex integer treated as decimal exponent; following identifier swallowed | Scan digits according to base; decimal exponent only in decimal literal | numeric boundary tests, 480 hex family cases |
| `.5` expressions refused | leading dot not recognized as numeric | Recognize dot followed by digit | leading decimal family |
| `type` / `export` table keys and locals refused | contextual names treated as hard keywords | Allow contextual identifier tokens; still fail closed for unsupported declarations | contextual identifier/table key families |
| `local a,b,c = 1,pcall(f)` lost return-role evidence for c | expansion assumed only one RHS expression | Only final unparenthesized call expands; use index relative to that expression | tail return expansion |
| `local a,b=(pcall(f))` suggested a role for nonexistent second result | parser erased grouping | Preserve parenthesized AST node; only one value | grouped call truncation |
| malformed `1abc` accepted by internal scanner | overpermissive numeric token | Reject invalid suffix, invalid decimal exponent | malformed numeric fixtures |
| Ten composite cases crossed 24k tokens | intentional normal-mode resource budget, not behavior change | Preserve normal fail-closed limit; optional large mode 160k bytes / 48k tokens; validate rewritten output too | paired normal / large cases |

## Reviewed feedback
`FeedbackProfile` records a bounded mapping from binding role + top suggested name + sorted strong evidence to a user-approved preferred name. This is explicit, local preference learning, not neural training. Matching does not depend on the original `v1` spelling. A different evidence pattern does not reuse the preference. Conflicting feedback is refused; reset the profile to change preferences. Maximum 128 rules. Learned names remain review-only and are not inserted into the automatic preview. A human can choose whether to manually apply one after reviewing the entire scope. Studio uses plugin settings; mobile is session-only. No code is sent to an external service.

Usage: analyze source, note the binding ID in Suggestions, open Learning, enter that ID and the preferred identifier, choose Teach reviewed name, then analyze again. In pure Luau: `local p=A.newProfile(); local r=A.analyze(source,p); A.teach(p,r.items[1],"worldPosition"); local next=A.analyze(otherSource,p)`.

## Regression process
1. Reproduce with an isolated, synthetic fixture. Never run arbitrary uploaded or editor code.
2. Determine if the failure is a correctness defect, a naming-quality issue, unsupported syntax, or resource-limit refusal.
3. Add a minimal test with an expected output or expected refusal. For executable synthetic code, compile both versions with official Luau and compare primitive return values including nil slots.
4. Correct the parser/evidence/verifier rather than hiding the failure. Re-run the fixed suite and every stress batch. A failed batch blocks validation.
5. For preferences rather than bugs, use explicit local reviewed feedback. Never automatically learn from untrusted code or treat a heuristic name as original.

## Remaining limitations
No full Luau grammar, CFG/SSA, whole-program type inference or neural model. Typed source and interpolation still fail closed. The reference graph uses an internal parser, not a proof of semantic equivalence; debug reflection and arbitrary runtime behavior are outside the test guarantee. Synthetic tests vary literals, whitespace, identifiers and compositional patterns; they are not thousands of independent real-world Roblox projects. No actual device FPS, Roblox UI, executor or Identity 8 testing. The expanded budget is opt-in and may stall slower devices. `loadstring` is used only in the CLI tests on synthetic fixtures, never by the installed analysis panel.
