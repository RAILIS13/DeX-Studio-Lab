# Semantic Identifier Recovery Engine V3

The new engine accepts source text only. It never executes the source, reads another application's memory, requests bytecode or transmits code over a network. The only execution of source text occurs in the separate test harness, exclusively for fixed synthetic fixtures.

## Source-informed design

Nine distinct reference archives were inspected. The two `luau-lsp` ZIPs had identical SHA-256 hashes. These are targeted file reviews, not exhaustive repository audits. All new engine code is an independent Luau implementation; the reference projects are not embedded or bundled.

| Reference archive | Inspected file(s) | Concept used or deliberately deferred |
|---|---|---|
| humanify-lua-main | `src/rename/scope.rs`, `src/llm/renamer.rs` | Separate lexical binding IDs from spelling, track reference spans; do not include an LLM. |
| Tovek-main | `ast/src/naming_evidence.rs`, `ast/src/naming_api.rs` | Record candidate evidence separately from runtime facts; use bounded evidence and argument/event roles. |
| unluac-rs-main | `docs/design/6.naming-and-generate.md`, `src/analysis/dataflow.rs` | Separate naming from source generation; deterministic name allocation and ambiguity handling. No bytecode or effect-analysis port. |
| luau-master | `Analysis/include/Luau/DataFlowGraph.h` | Distinguish lexical symbols from definitions and flow facts. V3 records assignments, not a full SSA/CFG. Also built official Luau CLI from this archive for validation. |
| luau-lsp-main | `src/operations/Rename.cpp` | Rename resolved references rather than global textual substitution. |
| full-moon-main | `full-moon/src/ast/visitors.rs`, `full-moon/src/ast/luau_visitors.rs` | Keep syntax roles distinct (table keys, expressions, declaration names); preserve original source spans. |
| LuauDecompiler-main | `README.md`, `src/lift/Lift.cpp` | Consider service/class literals and field-derived names; bytecode lifting not included. |
| medal-luau-decompiler-main | `README.md`, `ast/src/name_locals.rs` | Local naming separated from SSA and CFG reconstruction. |
| luau-decompiler-master (1) | `crates/luau-core/src/decompiler/lifter/naming.rs` | Separate binding identity from register names; repeated declaration/shadowing does not imply same binding. |

BetterDecompiler, PolarisHub and JTE were not among the supplied archives. No claim of porting or testing their code is made.

## Modules

- `Tokenizer`: source offsets, comments, literals and lexical tokens.
- `Semantic/ScopeParser`: recursive-descent statements, precedence-based expression parser, lexical scopes, local binding IDs, reference spans, assignment/call/member events, function captures. Declarations become visible after initializers; recursive local functions are bound before their bodies; repeat locals remain visible in `until`.
- `Semantic/RoleCatalog`: syntactic role hints for methods, properties, events, argument slots, constructors and multiple return values.
- `Semantic/EvidenceGraph`: evidence from declaration values, assignments, properties and calls; four bounded alias passes for single-write bindings; limited call-to-parameter evidence and review-only function roles. A syntactic API spelling is not proof of runtime type or callee identity.
- `Semantic/RewriteVerifier`: sorted source-span edits, reparse, compare every significant token and lexical binding ID; decline all edits on mismatch.
- `InferenceEngine`: candidate ranking, collision avoidance against existing identifiers, confidence margin, orchestration. Evidence weights are ordinal heuristics, not probabilities.

## Policy and limits

High-scoring names with a sufficient lead can enter the preview. Competing strong evidence is review-only. Existing named bindings and globals are not renamed. All candidate names are globally unique within a chunk (more conservative than necessary). Original whitespace, comments and literal text are retained. The verifier checks the reference graph under the supported grammar, not full runtime equivalence. Reflective/debug code may observe names; users must review results. Function names inferred only from a property write remain suggestions. Some ambiguous aliases remain review-only.

Supported: ordinary untyped Luau source, local declarations, parameter lists, loops, branches, closures, table constructors, member/index access, calls, compound assignments and conditional expressions. Unsupported syntax such as type annotations, type aliases, casts, interpolated strings and other unimplemented language constructs is rejected without rewriting. Parser is not the complete official grammar or type checker. 100 KB / 24,000 token / nesting budgets apply. No complete CFG, SSA, neural inference, exact-name recovery or decompiler. No executor-specific integration. No actual Roblox FPS or UI tests.
