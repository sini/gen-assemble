# THE SECOND TEST OUTPUT — cells whose subject is an ERROR MESSAGE, and why they cannot live in
# `flake.tests`.
#
# THAT the assembly refuses on an unmet substrate precondition is a boolean, and `ci/tests/protocol.nix`
# already asserts it with `tryEval` (`test-an-unmet-substrate-is-refused-by-name`). WHICH precondition
# failed, and WHETHER the refusal still names the record a consumer needs to move the pin, is a claim
# about the message — and `tryEval` returns `{ success, value }` and DISCARDS the text, so a suite of
# booleans alone is equally satisfied by a `require` that refuses for the wrong reason, or that stops
# naming the record, as by the one landed today. nix-unit's `expectedError` is the assertion for that,
# and this is where it goes.
#
# ★ WHY A SECOND OUTPUT RATHER THAN A SECOND SUITE. The batch asserter behind `checks.default`
# evaluates `t.expr == t.expected` UNCONDITIONALLY and quantifies over `config.flake.tests` and
# nothing else, so a cell with no `expected` and a throwing `expr` CRASHES that gate rather than
# failing it. Hosting these on `flake.testsError` puts them outside that quantifier while keeping
# them live on the nix-unit path. The split is structural, not conventional: this file is not under
# ./tests, which is the whole of `testModules`.
#
#   nix-unit --flake ./ci#tests        # the suites
#   nix-unit --flake ./ci#testsError   # these cells
#
# ★★ `expectedError.msg` IS SEARCHED, NOT WHOLE-MATCHED, so a pattern naming a PREFIX of the message
# passes against a message that says something else after it — which would make this cell agree with
# the very rewording it exists to catch. The pattern is anchored at both ends and built by ESCAPING
# THE LITERAL TEXT rather than by hand.
{
  genAssemble,
  genAssembleUnmet,
  lib,
  prelude,
  ...
}:
let
  exactly = msg: "^" + lib.escapeRegex msg + "$";
  # gen-prelude's refusal text, composed with this library's own literal door, field and accepted
  # set: every assertion kept, none of gen-prelude's wording copied.
  inherit (prelude) refusals;

  forced = v: builtins.deepSeq v v;
  contributionUnknown =
    name: keys:
    "gen-assemble: the contribution `${name}` offers ${builtins.toJSON keys}, which this protocol does not carry. "
    + "The record is total over ${
      builtins.toJSON [
        "name"
        "nodes"
        "parentGraph"
        "importGraph"
        "edgeGraphs"
        "decls"
        "kindById"
      ]
    }, and an unknown key is refused here rather than dropped, because a dropped key is a layer's "
    + "content vanishing with nothing said.";

  # `genAssembleUnmet` is this library over `gen-scope` pinned one commit before the declared vertex
  # order landed — at that pin the substrate does not publish `mkRoots` at all, so the ENTRY check
  # (`publishes-mkRoots`) is the one unmet precondition, and the three checks it gates are correctly
  # UNEVALUATED rather than reported as additional failures (`ci/tests/protocol.nix`'s own
  # `test-an-unevaluable-probe-is-not-reported-as-a-failing-property` is the live control for that
  # half). `require` never forces the contribution list before it throws — the check is a property of
  # the pinned substrate, not of what is being assembled — so an empty list reaches the same message.
  unmetSubstrateNamesTheRecord =
    "gen-assemble: the pinned gen-scope does not meet 1 of this library's 1 substrate preconditions, "
    + "so an assembly built on it would be wrong with no diagnostic. publishes-mkRoots: the substrate "
    + "must publish `mkRoots` — a pin predating it carries the retired constructor, whose result "
    + "is a bare node map with no declared order in it, so nothing downstream can read an order that "
    + "was never returned. Move the `scope` pin to a substrate where these hold.";
in
{
  # An unknown root argument is refused by name before `forced` resolves anything, so the throwing
  # `src` is never reached.
  flake.testsError.root-entry.test-an-unknown-root-argument-is-refused-by-name-before-any-dependency = {
    expr = builtins.deepSeq (import ../default.nix {
      inherit prelude;
      src = _: throw "tests-error rootPlanted: a dependency was resolved before the check";
      bogus = 1;
    }) true;
    expectedError.msg =
      "^"
      + prelude.escapeRegex (
        prelude.refusals.unknownOption "gen-assemble" (builtins.attrNames (
          builtins.functionArgs (import ../default.nix)
        )) "bogus"
      )
      + "$";
  };

  flake.testsError = {
    # ── THE IDENTIFIER DOORS ──
    # A record handed where a name goes — the node VALUE in place of its identifier — used to abort
    # past `tryEval` with the evaluator's coercion error. Each door now refuses it by its own name.
    # `idsOf` is read through `length` because the refusal must reach a caller that never forces an
    # element; a guard living inside the elements would pass a deep-forcing cell and fail this one.
    test-mkId-refuses-a-record-type-by-name = {
      expr = genAssemble.mkId { name = "a"; } "web1";
      expectedError.msg = exactly "gen-assemble.mkId: the type is a set, expected a string";
    };
    test-mkId-refuses-a-record-name-by-name = {
      expr = genAssemble.mkId "host" { name = "a"; };
      expectedError.msg = exactly "gen-assemble.mkId: the name is a set, expected a string";
    };
    test-parseId-refuses-a-record-by-name = {
      expr = genAssemble.parseId { name = "a"; };
      expectedError.msg = exactly "gen-assemble.parseId: the identifier is a set, expected a string";
    };
    test-idsOf-refuses-a-record-name-before-any-element-is-read = {
      expr = builtins.length (genAssemble.idsOf "host" [ { name = "a"; } ]);
      expectedError.msg = exactly "gen-assemble.idsOf: a name is a set, expected a string";
    };
    test-idsOf-refuses-a-record-type-by-name = {
      expr = builtins.length (genAssemble.idsOf { name = "a"; } [ "web1" ]);
      expectedError.msg = exactly "gen-assemble.idsOf: the type is a set, expected a string";
    };

    test-unmet-substrate-refusal-names-the-record = {
      expr = genAssembleUnmet.assemble { } [ ];
      expectedError.msg = exactly unmetSubstrateNamesTheRecord;
    };

    # ── THE DOOR CHECKS ──
    # `assemble` and `unionContributions`'s own messages, from gen-prelude's `checkOptions` at the
    # options step; catchability alone is `ci/tests/door-checks.nix`'s job, this is WHICH refusal
    # fired (R6: the published door first, the shared construct as secondary detail).
    test-assemble-unknown-option-names-the-door = {
      expr = genAssemble.assemble { zzasm7q2v = 1; };
      expectedError.msg = exactly (
        refusals.unknownOption "gen-assemble.assemble" [ "kinds" "strategies" "strict" ] "zzasm7q2v"
      );
    };
    test-assemble-non-set-argument-names-the-door = {
      expr = genAssemble.assemble 1;
      expectedError.msg = exactly (
        refusals.optionsNotASet "gen-assemble.assemble" [ "kinds" "strategies" "strict" ] 1
      );
    };
    test-unionContributions-unknown-option-names-the-door = {
      expr = genAssemble.unionContributions { zzasm7q2v = 1; };
      expectedError.msg = exactly (
        refusals.unknownOption "gen-assemble.unionContributions" [ "strategies" ] "zzasm7q2v"
      );
    };
    test-unionContributions-non-set-argument-names-the-door = {
      expr = genAssemble.unionContributions 1;
      expectedError.msg = exactly (
        refusals.optionsNotASet "gen-assemble.unionContributions" [ "strategies" ] 1
      );
    };

    # ── MALFORMED CONTENT LAYERS ──
    # Two contributions are malformed in each cell: the refusal names the first in declared order.
    test-a-non-set-decls-names-its-contribution = {
      expr = forced (
        genAssemble.unionContributions { } [
          {
            name = "good";
            nodes = [ "a" ];
            decls.a.x = 1;
          }
          {
            name = "broken";
            decls = 5;
          }
          {
            name = "later";
            decls = "text";
          }
        ]
      );
      expectedError.msg = exactly "gen-assemble: contribution `broken` requires a set for decls";
    };
    test-a-non-set-decls-entry-names-its-contribution-and-id = {
      expr = forced (
        genAssemble.unionContributions { } [
          {
            name = "good";
            nodes = [ "a" ];
            decls.a.x = 1;
          }
          {
            name = "absent";
            decls.a = null;
          }
          {
            name = "bad";
            decls.a = 5;
          }
          {
            name = "later";
            decls.a = "text";
          }
        ]
      );
      expectedError.msg = exactly "gen-assemble: contribution `bad` requires a set for decls.a";
    };
    test-a-non-set-kindById-names-its-contribution = {
      expr = forced (
        genAssemble.unionContributions { } [
          {
            name = "good";
            nodes = [ "a" ];
            kindById.a = "host";
          }
          {
            name = "broken";
            kindById = 5;
          }
          {
            name = "later";
            kindById = "text";
          }
        ]
      );
      expectedError.msg = exactly "gen-assemble: contribution `broken` requires a set for kindById";
    };
    test-a-non-set-contribution-at-index-0-names-its-index = {
      expr = forced (
        genAssemble.unionContributions { } [
          5
          "later"
        ]
      );
      expectedError.msg = exactly "gen-assemble: contribution at index 0 requires a set";
    };
    test-a-non-set-contribution-after-valid-names-its-index = {
      expr = forced (
        genAssemble.unionContributions { } [
          {
            name = "good";
            nodes = [ "a" ];
            decls.a.x = 1;
          }
          5
          "later"
        ]
      );
      expectedError.msg = exactly "gen-assemble: contribution at index 1 requires a set";
    };

    # ── THE CONTRIBUTION'S PRIOR KEYS ──
    # A contribution declares its members under `nodes` and their kinds under `kindById`, the field
    # `mkRoots` takes. The prior keys are not aliases: each is an unknown key of the closed record,
    # refused by name with the protocol's plain text.
    test-a-contribution-offering-types-is-refused-by-name = {
      expr = forced (
        genAssemble.unionContributions { } [
          {
            name = "layer";
            types.a = "host";
          }
        ]
      );
      expectedError.msg = exactly (contributionUnknown "layer" [ "types" ]);
    };
    test-a-contribution-offering-vertices-is-refused-by-name = {
      expr = forced (
        genAssemble.unionContributions { } [
          {
            name = "layer";
            vertices = [ "a" ];
          }
        ]
      );
      expectedError.msg = exactly (contributionUnknown "layer" [ "vertices" ]);
    };
  };
}
