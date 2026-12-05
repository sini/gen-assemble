# gen-assemble — agent capability sheet

> **Library class: reference-grade.** Deletion requires a domain argument — wrong abstraction, subsumption by another construct, or theory-unsoundness; a usage count is inadmissible as a deletion ground (P7, 2026-08-17).

## Scope

The **shared framework toolkit**: the protocol a framework wraps around the one call that builds a
node set from many layers' contributions — the union, the identifier convention, and the structural
declarations the evaluator demands — held once here instead of rewritten by every framework.

**The library exports NINE names**, listed under [Exports](#exports). `lib/default.nix` is a
**function of the injected substrate** — `{ prelude, scope, algebra }` — returning the toolkit, so
every command that reads the surface has to apply it first; the ones below do. The three substrate
defects the constructs were blocked on have all landed, and **the refusal they motivated is still
content**: `substratePreconditions` publishes the properties this library depends on, and an
assembly over a substrate failing any of them refuses to evaluate by name rather than serving a
wrong answer. Two of those three failed silently, which is why the refusal is a construct here and
not a release note.

**In the hub roster, in the `framework` stratum.** `gen/lib/mkGenLibs.nix` binds `assemble` by
CONSTRUCTION — `import "${genInputs.gen-assemble}/lib" { … }` with the substrate passed in — rather
than by re-exporting a self-resolved `.lib`, and declares its stratum explicitly, because the
roster's stratum declaration is total by design: "a member with no entry here is a build error, never
a member of an implicit residue bucket". The ruled timing was that the entry lands **with the first
content migration, in the same batch**, and it did. Either entry works: `inputs.gen-assemble.lib`
applied to a substrate, or the hub's `gen.lib.roster.assemble`.

## Not this library's job

Quoted text is the owner's own `flake.nix` `description` field, verbatim.

The whole risk of a shared toolkit is that it grows into the junk drawer every ecosystem gets, so
this table is the sheet's load-bearing half while the export surface is empty. The discriminator is
not taste — it is the membership criterion in the next section.

| Responsibility                                                                     | Owner                                                                                                                                                                                                                                                                                                                                                                                       |
| ---------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Evaluating anything at all** — forcing a node, building the node set             | `gen-scope` — "gen-scope: demand-driven attribute grammar evaluator over algebraic scope graphs". The toolkit composes the argument to that call and never becomes the call. Limb 3 of the criterion is exactly this line                                                                                                                                                                   |
| **Identity minting** — deciding what a node IS                                     | `gen-schema` ("typed record registry with extension points for the pure-gen module system") and `gen-scope`. Identity has exactly ONE authority; a toolkit copy is a second one, which is why this is refused rather than merely absent. The toolkit's identifier convention is **addressing**, a different job — one spelling for one node, so two layers naming the same thing land on it |
| **The graph union operation itself**                                               | `gen-scope`, whose published `overlays` accessor is what the toolkit composes. The toolkit chooses when to call it and refuses reserved labels at its own boundary; the monoid is the substrate's                                                                                                                                                                                           |
| **The layered fold itself**                                                        | `gen-algebra` — "gen-algebra: pure Nix algebra — records, intensional functions, either". The ordered content fold is its `foldLayers` / `foldLayersTraced`; the toolkit supplies the ordered contribution list, never a second fold                                                                                                                                                        |
| **Graph traversal, reachability, cycle detection**                                 | `gen-graph` — "gen-graph: accessor-based graph query combinators". Never re-implemented here                                                                                                                                                                                                                                                                                                |
| **The contribution DIMENSION** — a host graph, an env graph, an aspect graph       | The **caller**. A dimension is per-caller by construction; a canned host/env graph fails limb 1 and is refused. The three measured assemblies differ in kind here, not by a knob                                                                                                                                                                                                            |
| **The COMPUTATION over a dimension**                                               | The **caller**, for the same reason: three algorithms differing in kind means no framework writes *the same* one                                                                                                                                                                                                                                                                            |
| Stratified layered resolution of a settings value, schema validation, the ref scan | `gen-settings` — "gen-settings — stratified settings resolution as a pure layered fold, with refs-as-data, structured provenance, and the graduated injection construct". Its assembly-band content is destined here and **has not moved**; its schema validation and ref scan are destined for `gen-types` and the schema/identity libraries instead, and leave regardless of this library |
| Aspect-oriented composition and the aspect graph's facts                           | `gen-aspects` — "gen-aspects: aspect-oriented composition types (pure-gen, re-hosted on gen-merge)". It publishes facts and imports nothing; the toolkit is the *something* that calls the evaluator with them                                                                                                                                                                              |
| The module system's merge half                                                     | `gen-merge` — "gen-merge — pure-Nix byte-mode module MERGE engine (evalModuleTree) for the pure-gen module system". Whether its refusing merge transfers to the toolkit's label collision is an **open scan**, not a settled no                                                                                                                                                             |
| Cross-flake federation, origin-labelled subgraphs                                  | `gen-link` — "gen-link: cross-flake aspect federation over origin-labeled subgraphs". Origin distinguishes **flakes**; this library's contributors are layers sharing one origin, so that prior art is related in discipline and not in form                                                                                                                                                |
| General list/attr utilities                                                        | `gen-prelude` — "gen-prelude: vendored, nixpkgs-lib-free pure utilities for the gen ecosystem"                                                                                                                                                                                                                                                                                              |

### The membership criterion — the actual discriminator

A construct belongs to this toolkit **iff all three hold**:

1. **EVERY framework that assembles a graph must otherwise write it.**
2. **NOTHING IN THE SUBSTRATE IS DEFINED IN ITS TERMS** — the dependence runs one way, from this
   library down into the substrate and never back. This is a direction-of-dependence constraint, not
   "it exports no substrate vocabulary"; a library can satisfy the second while violating this one.
3. **It does not EVALUATE.**

Limb 2 has **no enforcement instrument today** — the direction-of-dependence lint is confirmed absent
with live controls — so it is checked by reading, over every member of the hub roster's `substrate`,
`modules` and `aspects` buckets. Do not read a green CI as evidence for it.

**The one construction error to avoid.** *A toolkit that reads the graph-shape half and the content
half as one operation has already failed.* Shape combines by a commutative, associative, idempotent
union and must not depend on arrival order; content arrives as an **ordered** contribution list and
folds by positional authority, with the order a parameter of the assembly and never derived from a
kind hierarchy. Merging the two is the design error this library exists to not make, and it is a
single-attrset-merge away at all times.

## Exports

Nine names, and the list is **exact**: `ci/tests/surface.nix` holds the library to it *and* asserts
this sheet's [drift-check](#drift-check) block against the same literal, so a tenth export fails the
suite until both are stated. The document cannot rot away from the library without something going
red.

| Export                   | What it is                                                                                                                                                                                                                                                                                                                                                                                                    |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `assemble`               | `assemble { kinds?; strategies?; strict?; } contributions` (a closed options set first, den-hoag-7gp66 P2). The protocol's one entry: unions the contributions, hands the result to the substrate's constructor, and is bound THROUGH the precondition check. Returns the substrate's `{ nodes, nodeOrder }` unchanged                                                                                        |
| `union`                  | `union { strategies?; } contributions`. The union alone, for a consumer that wants the merged contribution before it reaches the constructor — which is also the only point at which the union's order-independence is observable. It is the boundary the protocol's own refusals sit at: the reserved and colliding labels, and the DECLARED-MEMBERSHIP refusal of an edge endpoint no contribution declared |
| `reserved`               | The labels the substrate privileges (`P`, `I`) with the relation each carries, published so a caller reads the reservation rather than discovering it from a throw                                                                                                                                                                                                                                            |
| `mkId`                   | `mkId "host" "web1"` ⇒ `"host:web1"`. The identifier convention, whose job is ADDRESSING — two layers naming one node must land on it                                                                                                                                                                                                                                                                         |
| `parseId`                | The inverse. Refuses by name on a bare name or on an empty half, rather than answering with a plausible-looking record that addresses nothing                                                                                                                                                                                                                                                                 |
| `idsOf`                  | `idsOf "host" [ "web1" "db1" ]` ⇒ the ids in the caller's order, which is a declaration and not this library's to lose                                                                                                                                                                                                                                                                                        |
| `separator`              | The `":"` the convention is written with, exported so a caller composes with it instead of re-spelling it                                                                                                                                                                                                                                                                                                     |
| `structuralDecls`        | `structuralDecls nodes` ⇒ the `children` and `imports` bodies the evaluator READS, under a nested carrier so that no flat name means two different things                                                                                                                                                                                                                                                     |
| `substratePreconditions` | The checks as data — record, property, met — so a consumer can read WHICH substrate properties this library depends on instead of discovering them from a refusal                                                                                                                                                                                                                                             |

Entry: `inputs.gen-assemble.lib` (flake) or `import ./lib` (standalone). Both are **functions** of
`{ prelude, scope, algebra }`, and the root `default.nix` is that same function rather than a value.
gen-assemble declares no inputs of its own, so there is nothing to fetch and nothing to pin: the
substrate arrives INJECTED and is constructed inside the consumer's own evaluation, which is the
gen↔gen boundary rule's shape. `ci/tests/surface.nix` checks the formals rather than describing them.
The root `default.nix` also carries its own `wire ? { deps, resolve, lock }: import ./lib deps` formal,
the seam that hands `{ prelude, scope, algebra }` to `./lib` as `deps` and, on the same record, the
shim's lock-parameterised `follows` resolver — a formal is an INPUT channel and cannot carry a value
out, so this argument is the only outward channel the shim has. Overriding `wire` is how a cell reads
the shim's own formal-to-path map AND its own resolver, with nothing fetched, no path restated and no
fold transcribed.

## Entry points by task

| Task                                                                      | Reach for                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| ------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Run the suite                                                             | `nix develop ./ci --command ci` — guarded; `nix flake check ./ci`, the command CI runs, is unguarded (`.github/workflows/ci.yml`, `working-directory: ci`)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| Run one suite, or the suite as bare nix-unit                              | `nix develop ./ci --command ci purity` · `nix-unit --flake ./ci#tests` (unguarded: blind to an untracked cell)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| Get a shell with the locked nix-unit, plus `ci` / `fmt` / `repl` commands | `nix develop ./ci` (or `direnv allow` — `.envrc` is `use flake ./ci`)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| Open the REPL                                                             | `nix repl --impure --file ci/repl.nix`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| Format                                                                    | `cd ci && nix fmt -- --ci`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| Add an export                                                             | Write it in `lib/`, then update `ci/tests/surface.nix`, this sheet's **Exports** table and its **Drift check** block, and the canonical reference — three surface cells fail until you do                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| Read what a contribution may carry                                        | `lib/contribute.nix`'s `contributionKeys`. The record is TOTAL over those seven: an unknown key is refused by name at the constructor, never dropped. `kinds` is NOT one of them — it is a parameter of the CALL, and offering it on a contribution is refused by name against the same seven                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| Give a node a KIND through the protocol                                   | `types` on the contribution, `kinds` on the `assemble` CALL. The split is FACT vs VOCABULARY: a `types` entry is what one layer says about one node, so it rides the contribution and folds by position; a kind registry carries the `below` relation every kind is ranked in, so it is ONE PER ASSEMBLY and sits beside `strategies` and `strict`. A per-layer registry would need those relations merged across layers with no order semantics to settle the merge — the shape `edgeGraphs` label collisions are already refused under — and deriving it from the union'd `types` would auto-register every spelling, which is the free-form kind set the substrate's registry exists to close. Omit it and a contribution declaring no kind assembles unchanged; declare a kind without it, or a spelling it does not carry, and the substrate refuses by name |
| Declare that a node exists                                                | A contribution's `vertices` — the DECLARED-MEMBERSHIP carrier, and the ONLY thing that says which nodes exist. A list of ids, combined across contributions by SET UNION (one isolated vertex per id, overlaid, so the graph monoid supplies the union and no ordering rule is owed). A declared id no relation contains is a root. An id a graph carries as a vertex is a MENTION, not a declaration — it does not declare, and since the landing below it does not slip through either: it must be backed by some layer's `vertices`                                                                                                                                                                                                                                                                                                                            |
| Work out why an id was refused as undeclared                              | The DECLARED-MEMBERSHIP REFUSAL in `lib/contribute.nix`. Every id a contribution NAMES is checked against the declared member union, at the union boundary and unconditionally, over the THREE channels that exhaust what the constructor reads to build its node set — see the row below. The union is GLOBAL, so one layer may relate, or say something about, what another declared; the diagnostic names the layer whose contribution carried it, the edge label or graph or content family, and the missing id. `undeclaredEndpoints`, `undeclaredGraphVertices` and `undeclaredContentKeys` render those facts as data (published from `lib/contribute.nix`, deliberately not on the nine-name library surface). It does **not** ride `strict`                                                                                                              |
| Know which channels the membership refusal covers                         | ALL THREE, which is what closes the universal in the row above. (1) EDGE ENDPOINTS — both sides of every edge of every family (`parentGraph` under `P`, `importGraph` under `I`, each `edgeGraphs` label). (2) GRAPH VERTEX SETS — the ISOLATED members, those no edge touches; endpoints are channel 1 and are SUBTRACTED, so the two shape channels partition rather than double-report (load-bearing: the substrate's `edge` puts both endpoints into the vertex set too). (3) CONTENT KEYS — every key of `decls` and `types`. Each was measured admitting an undeclared node on a green run before it was closed, and each is armed in CI by a seed that fires it alone                                                                                                                                                                                      |
| Find what the toolkit's content is answerable to                          | The framework-toolkit library spec in the architecture papers repository — the membership criterion, the four refusals, the ordered-fold/commutative-union split, and the derived cost table                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| Read which substrate properties are depended on                           | `lib/preconditions.nix`, or `substratePreconditions` at runtime. Each check is a PROPERTY probe naming its record, never a version comparison, and the suite arms them against a real unmet pin                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |

## Measured traps

<!-- gen-citations:begin -->

Every row was measured **in this repository**. Commands are given so each is re-runnable rather than
trusted. Where a row contradicts a sibling library's sheet, this one was re-measured here and the
difference is stated.

★ **The rows quoting a cell name or a suite total were measured while the library was a shell**, and
those readings are left as the readings they were rather than rewritten to today's figures: the trap
is the finding, the count was only the instrument that exposed it. The live surface and the live
suite total are in [Drift check](#drift-check) below.

| Trap                                                                                                                                                                                                                                                                                                                                            | Evidence                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`AGENTS.md` and `.envrc` both match a GLOBAL gitignore** — a plain `git add` silently adds neither. `git add -f` is needed on the **first** add only; once tracked they stage normally                                                                                                                                                        | Hit live here: `git add .envrc …` aborted with *"The following paths are ignored by one of your .gitignore files: .envrc"* and staged nothing. `git check-ignore -v --no-index AGENTS.md .envrc README.md .gitignore` names `~/.config/git/ignore:22:/AGENTS.md` and `~/.config/git/ignore:18:.envrc`, and reports **nothing** for `README.md` / `.gitignore` — so the predicate discriminates rather than matching everything                                                                                |
| **`git check-ignore` WITHOUT `--no-index` skips TRACKED paths**, so it goes quiet on exactly the file whose rule you just confirmed                                                                                                                                                                                                             | Measured here after `.envrc` was staged and `AGENTS.md` was not: `git check-ignore -v .envrc AGENTS.md` reports **only** `AGENTS.md`, exit 0. The same command with `--no-index` reports both. ★ Sibling sheets state this as "reports clean / exit 1"; that is the all-tracked case, and the discriminating form is the one above                                                                                                                                                                            |
| **nix-unit collects only cells named `test-*`. A cell that loses the prefix vanishes and the run reports GREEN** — the count moves 5/5 → 4/4 with no diagnostic anywhere                                                                                                                                                                        | Renaming test-lib-exports-nothing to `lib-exports-nothing` in `ci/tests/surface.nix` and re-running gave `🎉 4/4 successful`, exit **0**. Reconcile declared-vs-collected **both ways** rather than reading the count (command below)                                                                                                                                                                                                                                                                         |
| **An untracked file under `ci/tests/` is invisible to the flake — including a deliberately failing one.** New test files must be `git add`ed before any `nix` invocation, or the run is green about a tree that does not contain them                                                                                                           | A probe asserting `expr = 1; expected = 2;` was written to ci/tests/staging.nix and left untracked: `🎉 5/5 successful`, exit **0**. Positive control, same file, same run afterwards: `git add` it and the suite reports `😢 5/6`, exit **1**, naming staging.test-untracked-file-is-invisible. The green was invisibility, not absence                                                                                                                                                                      |
| **`nix flake check` and nix-unit are different oracles.** `checks.default` is a homegrown batch asserter that forces every `expr`; nix-unit's `expectedError` is unassertable — so a guard cannot be tested for its own firing, and no check whose failure cannot be observed belongs under `flake.tests`                                       | Both armed here. Setting surface.test-lib-exports-nothing's expectation to `[ "sentinel" ]`: `nix flake check` (cwd `ci/`, the workflow's own command) exits **1** with `error: FAIL surface.test-lib-exports-nothing: got [], expected ["sentinel"]`; nix-unit exits **1** with `😢 4/5`. Both catch a wrong value; neither can assert that a *throw* happened. This matters more here than elsewhere: the toolkit's specified preconditions are **refusals**, and a refusal cannot be tested on this output |
| **A bare-leaf nix-unit target reports `0/0` — a false pass.** Establish a suite is non-vacuous before reading its green                                                                                                                                                                                                                         | Every absence claim in this suite carries an in-suite positive control: the purity scan's `test-detector-catches-injected-violation` asserts the scan returns the injected token's violation on a source list carrying a planted tether; the surface suite's mention predicate is made to read `false` in the same run; and each refusal has a clean arm through the same `throws` predicate. The live cell total is in **Drift check**                                                                       |
| **The purity scan reaches `lib/` — verified, not assumed.** An absence claim over source needs the scan armed, because an empty `lib/` or a broken `readDir` reports clean                                                                                                                                                                      | Injecting `let _sentinel = { lib }: lib.id; in` into `lib/default.nix` failed `purity.test-library-source-is-nixpkgs-lib-free`, naming both tokens: `[ "…/lib/default.nix: 'lib.'" "…/lib/default.nix: '{ lib }'" ]`. Reverted; the suite returns to 5/5                                                                                                                                                                                                                                                      |
| **The surface tripwire is armed, not decorative**                                                                                                                                                                                                                                                                                               | Changing `lib/default.nix` from `{ }` to `{ sentinel = true; }` failed surface.test-lib-exports-nothing in the same run in which the other four passed: `😢 4/5`. Reverted                                                                                                                                                                                                                                                                                                                                    |
| **The root flake has no `flake.lock`, and that is a consequence rather than an omission** — it declares zero inputs. `ci/flake.lock` is the only lock, and it is what the acceptance run uses                                                                                                                                                   | `flake.nix` has no `inputs` attribute; gen-prelude and gen-algebra are the same shape and likewise ship no root lock. Measured across the 20 roster members: the 18 that carry a root lock all declare inputs                                                                                                                                                                                                                                                                                                 |
| **`nix develop ./ci` WRITES to the working tree**: git-hooks-nix installs `.git/hooks/pre-commit` and generates `.pre-commit-config.yaml` at the repository root                                                                                                                                                                                | Observed on the first `nix develop ./ci` here: *"git-hooks.nix: updating …/gen-assemble repo"*, then *"pre-commit installed at .git/hooks/pre-commit"*. `.pre-commit-config.yaml` is in `.gitignore` for this reason — do not stage it, and do not read its appearance as an untracked-file surprise                                                                                                                                                                                                          |
| **The drift-check command carried by sibling sheets does not run.** `nix eval --json --expr 'builtins.attrNames (import ./lib)'` aborts in pure evaluation mode — a relative path in an `--expr` resolves to an absolute one, which pure mode forbids. A sheet's own verification command failing is the quiet version of an unverifiable claim | Measured here and, as a control, in a sibling: both abort with `error: access to absolute path '…/lib' is forbidden in pure evaluation mode`, and both answered `[]` under `--impure`. The `--file` form this sheet used instead has since died for a different reason — see the row below                                                                                                                                                                                                                    |
| **AND THE `--file … --apply` FORM DIES THE MOMENT `lib/default.nix` BECOMES A FUNCTION OF ITS SUBSTRATE.** A drift check is the one command whose failure nobody notices: a reader who does not run it takes the stale output printed beside it as the answer                                                                                   | Measured here at the content commit: `nix eval --json --file lib --apply 'x: builtins.attrNames x'` ⇒ `error: expected a set but found a function: «lambda @ …/lib/default.nix:35:1»`. The same change broke `ci/repl.nix`, whose `// genAssemble` splice got the same error for the same reason. Both are repaired here, and the repair puts the substrate resolution in **one** place: `ci/repl.nix` builds the value and the drift check applies through it                                                |
| **`nix fmt -- --ci` run from a LINKED WORKTREE formats the MAIN CHECKOUT and reports green about a tree it never touched** (treefmt resolves the tree root via `.git/config`, and a worktree's `.git` is a pointer *file*). Not triggered here — this is a normal checkout — but it will bite anyone who takes a worktree of this repo          | The shared CI module sets `projectRootFile = null` precisely to select treefmt's native `git rev-parse --show-toplevel` detection for this reason; its own comment records that `--tree-root` is rejected by the wrapper and `TREEFMT_TREE_ROOT_FILE` is ignored. Verify which tree was touched (`git status`) rather than reading the formatter's exit code                                                                                                                                                  |

<!-- gen-citations:end -->

## Theory

The toolkit claims **one** result, and claims it for the shape half only.

**Implements** *(realized by `lib/contribute.nix`'s shape half — `union`'s `parentGraph`,
`importGraph` and label space — and recorded here so the claim cannot be quietly swapped for a
weaker one)*

- **Mokhov 2017, *Algebraic Graphs with Class*** — the graph monoid: overlay is **commutative,
  associative and idempotent**, so combining contributed graph shape is order-independent, and the
  toolkit's union may not introduce an arrival-order dependence the operation does not have. The
  substrate's `overlays` accessor is the published site of that operation; this library composes it.

**Not a citation, and deliberately so: the CONTENT half.** `decls` and `types` arrive as an
**ordered contribution list** and fold by **positional authority** — a project ruling, not an
academic result, and the toolkit does not abort on two layers contributing content for one node. The
declared order is a **parameter of the assembly**, never derived from a global → class → host → user
kind hierarchy, which would re-import the topology the agnosticism law forbids. Recorded here beside
the citation precisely because the two halves obey opposite disciplines and a reader who takes
Mokhov as covering both will build the wrong thing.

**The cost is DERIVED, not measured.** The union is `foldl'` over list concatenation, so it is
**O(n·V + n·E)** in contributing layers and total vertices — degree 1 in each, which makes it linear
in `n` at fixed total `V` and quadratic when per-contribution size is held fixed instead. Every price
is paid **once at assembly and never per call**. Benchmarking at the thousands-of-hosts bar is owed
and **has not been done**; no figure here is a measurement. The constructs now exist, which makes
that a debt rather than an impossibility.

**Checked invariant.** `lib/` is free of the nixpkgs lib, enforced by `ci/tests/purity.nix` over
`lib/**.nix` + `flake.nix` + `default.nix`; nixpkgs enters only in `ci/` (the nix-unit harness and
treefmt). Armed in this run — see the traps table.

## Drift check

The library is a function of its substrate, so the check has to APPLY one — and it applies the
acceptance run's own, resolved once in `ci/repl.nix` rather than a second time here. `--impure` is
what resolving a local flake from an expression costs.

```sh
nix eval --json --impure --file ci/repl.nix --apply 'r: builtins.attrNames r.genAssemble'
```

Current output (verbatim):

```json
["assemble","idsOf","mkId","parseId","reserved","separator","structuralDecls","substratePreconditions","union"]
```

★ **That block is not decoration — `ci/tests/surface.nix` parses it out of this file and asserts it
against the library's real surface.** It is the same literal the exact-list tripwire holds the
library to, so this document going stale is a failing test rather than something a reader has to
notice.

Reconcile the suite's declared cells against its collected ones, **both directions** — a `test-`
prefix lost in an edit reports green:

```sh
grep -rhoE '\btest-[A-Za-z0-9-]+' ci/tests/ | sort > /tmp/declared
nix-unit --flake ./ci#tests | grep -oE 'test-[A-Za-z0-9-]+' | sort > /tmp/collected
comm -23 /tmp/declared /tmp/collected   # declared but not collected — the silent-green case
comm -13 /tmp/declared /tmp/collected   # collected but not declared
```

★ **The character class must include `A-Za-z`, not just `a-z`.** A lowercase-only class truncates a
camelCase cell name at its first capital, so `test-parseId-refuses-an-empty-type` and
`test-parseId-refuses-an-empty-name` both reduce to `test-parse` — and a rename between two such
cells reconciles clean. Measured here: the lowercase class collapses 45 distinct names to 42.

Both directions are empty at this revision, 105 declared and 105 collected; the run is **105/105**
across three suites.

★ **`sort -u` the declared side, or the first direction reports a name that is in fact collected.**
The grep matches a cell name wherever it appears, including in a COMMENT about that cell —
`test-strip-premise-multiline-strings` is named in `ci/tests/purity.nix`'s header and defined below
it — so the raw declared list carries 106 lines for 105 names, and `comm` reads the duplicate as
uncollected. Measured here: `sort declared | uniq -d` names exactly that one cell, and `comm -23`
against `sort -u` is empty in both directions.

**Checks.** Test-runner invocation (from the repo root; CI runs the same command with
`working-directory: ci`):

```sh
nix develop ./ci --command ci                # the suites, guarded
nix develop ./ci --command ci --tests-error  # the error-plane cells, guarded
nix flake check ./ci                         # what CI runs; unguarded
```

Run the suites locally through `ci`: it refuses when anything under a declared read root is
unknown to git — any extension or name, `_`-prefixed included — and the remedy is `git add` or a
move. The bare `nix flake check ./ci` and `nix-unit --flake ./ci#tests` are unguarded: they read a
git-filtered copy of the tree, so an untracked cell is silently absent and the run stays green.
