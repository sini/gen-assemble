# THE ACCEPTANCE SURFACE for the contribution protocol.
#
# Every refusal here is ARMED: the seeded defect fails in the same run in which the clean arm passes,
# and each clean arm is stated beside its seed rather than in another suite. A refusal asserted
# without a firing seed is a cell that agrees with the defect it was written to catch.
{
  genAssemble,
  genAssembleUnmet,
  scope,
  prelude,
  algebra,
  ...
}:
let
  inherit (genAssemble)
    unionContributions
    assemble
    mkId
    structuralDecls
    ;

  # The protocol module itself, for the collision FACTS the published refusal renders. Read here
  # rather than through the surface because they are not a construct a consumer needs a name for —
  # what a consumer receives is the diagnostic, and this is what that diagnostic is made of.
  contribute = import ../../lib/contribute.nix { inherit prelude scope algebra; };

  # Two layers, each contributing shape, a labelled dimension and content for the SAME node — which
  # is the case the protocol exists for: co-contribution settled by position, not refused.
  #
  # ★ EACH DECLARES THE MEMBERS ITS OWN EDGES NAME, EXCEPT ONE, ON PURPOSE. `override` relates
  # `host:db1` to `env:prod` while declaring only `host:db1` and `role:primary`: `env:prod` is
  # BASE's declaration. That is the cross-contribution reference the membership refusal must not
  # refuse — the union is global, so a layer may relate what another layer declared — and it is
  # carried by the pair every other cell in this suite is built on rather than by a case of its own,
  # so a refusal that lost that legality would take most of this file down with it.
  base = {
    name = "base";
    nodes = [
      (mkId "host" "web1")
      (mkId "env" "prod")
      (mkId "group" "www")
    ];
    parentGraph = scope.graph.edge {
      from = (mkId "host" "web1");
      to = (mkId "env" "prod");
    };
    edgeGraphs = [
      {
        label = "M";
        graph = scope.graph.edge {
          from = (mkId "host" "web1");
          to = (mkId "group" "www");
        };
      }
    ];
    decls = {
      ${mkId "host" "web1"} = {
        tier = "base";
        region = "eu";
      };
    };
    kindById = {
      ${mkId "host" "web1"} = "host";
    };
  };
  override = {
    name = "override";
    nodes = [
      (mkId "host" "db1")
      (mkId "role" "primary")
    ];
    parentGraph = scope.graph.edge {
      from = (mkId "host" "db1");
      to = (mkId "env" "prod");
    };
    edgeGraphs = [
      {
        label = "R";
        graph = scope.graph.edge {
          from = (mkId "host" "db1");
          to = (mkId "role" "primary");
        };
      }
    ];
    decls = {
      ${mkId "host" "web1"} = {
        tier = "override";
      };
    };
  };

  # Every key the record carries, in one contribution. This is the positive control the totality
  # refusals below are read against: a constructor that refused everything would pass each of them.
  total = {
    name = "total";
    nodes = [ (mkId "host" "solo") ];
    parentGraph = scope.graph.node (mkId "host" "solo");
    importGraph = scope.graph.empty;
    edgeGraphs = [ ];
    decls = { };
    kindById = { };
  };

  # Two layers whose declared membership OVERLAPS, for the set-union half of the protocol.
  membersA = {
    name = "membersA";
    nodes = [
      (mkId "host" "a")
      (mkId "host" "shared")
    ];
  };
  membersB = {
    name = "membersB";
    nodes = [
      (mkId "host" "shared")
      (mkId "host" "b")
    ];
  };

  # ── FIXTURES FOR THE DECLARED-MEMBERSHIP REFUSAL ──
  # One layer declaring both endpoints of the edge it carries. The refusal arms below are this
  # contribution with one declaration removed, so each of them differs from a passing case in
  # exactly the fact under test.
  selfContained = {
    name = "selfContained";
    nodes = [
      (mkId "host" "a")
      (mkId "host" "b")
    ];
    parentGraph = scope.graph.edge {
      from = (mkId "host" "a");
      to = (mkId "host" "b");
    };
  };
  # The same contribution with one endpoint's declaration dropped — one per side, because reading
  # only `to` and reading both are two different libraries and a suite that seeds one side cannot
  # tell them apart.
  missingTarget = selfContained // {
    nodes = [ (mkId "host" "a") ];
  };
  missingSource = selfContained // {
    nodes = [ (mkId "host" "b") ];
  };

  # The cross-contribution reference: one layer declares a member, another relates it and declares
  # only its own. Legal — the declared member union is GLOBAL, and per-contribution attribution is
  # about which layer's text has to change, not about which layer's declarations count.
  declarer = {
    name = "declarer";
    nodes = [ (mkId "env" "prod") ];
  };
  referrer = {
    name = "referrer";
    nodes = [ (mkId "host" "w") ];
    parentGraph = scope.graph.edge {
      from = (mkId "host" "w");
      to = (mkId "env" "prod");
    };
  };

  # One contribution per EDGE FAMILY, each missing the same declaration, so the refusal is read
  # over all three relations a contribution can carry rather than over the containment one it
  # happens to be written beside.
  importer = {
    name = "importer";
    nodes = [ (mkId "host" "a") ];
    importGraph = scope.graph.edge {
      from = (mkId "host" "a");
      to = (mkId "profile" "shared");
    };
  };
  labeller = {
    name = "labeller";
    nodes = [ (mkId "host" "a") ];
    edgeGraphs = [
      {
        label = "X";
        graph = scope.graph.edge {
          from = (mkId "host" "a");
          to = (mkId "group" "ops");
        };
      }
    ];
  };

  # A vertex the GRAPH carries and no `nodes` key declares. Presence, not declaration: the
  # substrate's node set would absorb it either way, which is exactly why reading it as a
  # declaration would make the refusal agree with every edge it exists to refuse.
  graphBorne = {
    name = "graphBorne";
    nodes = [ (mkId "host" "b") ];
    parentGraph = scope.graph.overlays [
      (scope.graph.node (mkId "host" "a"))
      (scope.graph.edge {
        from = (mkId "host" "a");
        to = (mkId "host" "b");
      })
    ];
  };

  # ── FIXTURES FOR THE CONTENT-KEY HALF OF THE MEMBERSHIP REFUSAL ──
  # One contribution declaring the member its own content names. The arms below are this
  # contribution with one extra entry added under each family, so each of them differs from a
  # passing case in exactly the fact under test.
  contentDeclared = {
    name = "contentDeclared";
    nodes = [ (mkId "host" "a") ];
    parentGraph = scope.graph.node (mkId "host" "a");
    decls = {
      ${mkId "host" "a"} = {
        tier = "base";
      };
    };
    kindById = {
      ${mkId "host" "a"} = "host";
    };
  };
  ghostDecl = contentDeclared // {
    decls = contentDeclared.decls // {
      ${mkId "host" "ghost"} = {
        tier = "invented";
      };
    };
  };
  phantomType = contentDeclared // {
    kindById = contentDeclared.kindById // {
      ${mkId "host" "phantom"} = "host";
    };
  };

  # THE SHAPE THIS HALF WAS OPENED BY, kept verbatim: content under BOTH families for ids no layer
  # declared. It assembled green before the check covered content, and its `nodeOrder` carried the
  # two invented nodes.
  contentBorneGhosts = contentDeclared // {
    decls = contentDeclared.decls // {
      ${mkId "host" "GHOST"} = {
        t = 2;
      };
    };
    kindById = contentDeclared.kindById // {
      ${mkId "host" "PHANTOM"} = "host";
    };
  };

  # The cross-contribution reference on the CONTENT half: one layer declares a member, another says
  # something about it and declares only its own. Legal for the reason the relation half is — the
  # union is global — and it is the ordinary shape of a layered assembly rather than an edge case,
  # since a base enumerating members and an override describing them is what the ordered fold is for.
  memberOwner = {
    name = "memberOwner";
    nodes = [ (mkId "host" "shared") ];
  };
  contentSupplier = {
    name = "contentSupplier";
    nodes = [ (mkId "host" "own") ];
    decls = {
      ${mkId "host" "shared"} = {
        tier = "supplied";
      };
    };
  };

  # ── FIXTURES FOR THE ISOLATED-VERTEX HALF OF THE MEMBERSHIP REFUSAL ──
  # A STOWAWAY is a lone vertex overlaid into a contributed graph that no edge touches and no layer
  # declares. It is the third channel into the node set: the substrate absorbs a graph's nodes
  # whether or not any edge holds of them, so a stowaway invents a node exactly as an undeclared
  # endpoint or content key does. One per graph family, because the class is "a graph's vertex set"
  # and a suite that seeds one family is a suite about that family.
  stowawayParent = {
    name = "stowawayParent";
    nodes = [ (mkId "host" "a") ];
    parentGraph = scope.graph.overlays [
      (scope.graph.node (mkId "host" "a"))
      (scope.graph.node (mkId "host" "stowaway"))
    ];
  };
  stowawayImport = {
    name = "stowawayImport";
    nodes = [ (mkId "host" "a") ];
    parentGraph = scope.graph.node (mkId "host" "a");
    importGraph = scope.graph.node (mkId "profile" "stowaway");
  };
  stowawayLabelled = {
    name = "stowawayLabelled";
    nodes = [ (mkId "host" "a") ];
    parentGraph = scope.graph.node (mkId "host" "a");
    edgeGraphs = [
      {
        label = "S";
        graph = scope.graph.node (mkId "group" "stowaway");
      }
    ];
  };

  # ── THE FRAMEWORK'S KIND VOCABULARY ──
  # `kinds` is a parameter of the ASSEMBLY and not a contribution key, so it is bound once here and
  # handed to the calls whose fixtures declare a kind. `base` and `contentDeclared` both type their
  # node `host`, so ONE registry serves them both, and the unregistered-spelling cell reuses it
  # rather than growing a second: an unregistered kind is a spelling this registry does not carry,
  # which a one-kind registry states more directly than a second registry would.
  hostKinds = scope.mkKinds [ (scope.mkKind { } "host") ];

  # C1-SHAPED, and taken from the corpus's own primary scope rather than invented: three kinds, a
  # coordinate node among them, every node carrying a kind. This is the fixture for the two-paths
  # cell below, the one place the toolkit path and a direct constructor call are compared.
  corpusIds = [
    "bombazine"
    "damask"
    "faille"
    "seam:bombazine:faille"
  ];
  corpusDecls = {
    bombazine.spool = 1;
    damask.spool = 2;
    faille.spool = 3;
    "seam:bombazine:faille" = { };
  };
  corpusTypes = {
    bombazine = "thimble";
    damask = "thimble";
    faille = "bobbin";
    "seam:bombazine:faille" = "seam";
  };
  corpusKinds = scope.mkKinds (
    map (n: scope.mkKind { } n) [
      "thimble"
      "bobbin"
      "seam"
    ]
  );
  # The direct call a framework otherwise writes, and the protocol call that must answer the same.
  directly =
    kindById:
    scope.mkRoots {
      kinds = corpusKinds;
      parentGraph = scope.graph.nodes corpusIds;
      decls = corpusDecls;
      inherit kindById;
    };
  throughTheProtocol =
    kindById:
    assemble { kinds = corpusKinds; } [
      {
        name = "corpus";
        nodes = corpusIds;
        decls = corpusDecls;
        inherit kindById;
      }
    ];

  merged = unionContributions { } [
    base
    override
  ];
  reversed = unionContributions { } [
    override
    base
  ];

  built = assemble { kinds = hostKinds; } [
    base
    override
  ];
  builtReversed = assemble { kinds = hostKinds; } [
    override
    base
  ];

  # Denotational graph equality: `overlay` concatenates, so Mokhov's axioms hold up to the graph's
  # denotation and a LITERAL list comparison fails on a correct implementation.
  asSets = g: {
    nodes = builtins.sort builtins.lessThan (builtins.attrNames (builtins.groupBy (v: v) g.nodes));
    edges = builtins.sort builtins.lessThan (map (e: "${e.from}->${e.to}") g.edges);
  };

  throws = e: !(builtins.tryEval (builtins.deepSeq e 1)).success;
in
{
  flake.tests.protocol = {
    test-malformed-declaration-layers = {
      expr =
        map
          (
            decls:
            (builtins.tryEval
              (unionContributions { } [
                {
                  name = "first";
                  nodes = [ "a" ];
                  inherit decls;
                }
                {
                  name = "second";
                  nodes = [ "a" ];
                  decls.a.x = 1;
                }
              ]).decls.a
            ).success
          )
          [
            5
            { a = 5; }
            { a.y = 2; }
          ];
      expected = [
        false
        false
        true
      ];
    };
    # Catchable refusal on non-set `kindById` and non-set contributions, paired with good twins
    # and laziness controls (an unread sibling `decls` leaf stays unread, and `collisions` does not
    # force `kindById`).
    test-malformed-kindById-and-non-set-contributions = {
      expr =
        let
          good = {
            name = "good";
            nodes = [
              "a"
              "b"
            ];
            decls = {
              a.x = 1;
              b.x = throw "unread decls.b.x";
            };
            kindById.a = "host";
          };
          override = {
            name = "override";
            nodes = [ "a" ];
            kindById.a = "service";
          };
        in
        {
          nonSetKindById =
            map
              (
                kindById:
                (builtins.tryEval
                  (unionContributions { } [
                    good
                    {
                      name = "broken";
                      inherit kindById;
                    }
                  ]).kindById.a
                ).success
              )
              [
                5
                null
                { a = "service"; }
              ];
          goodTwinKindById =
            (unionContributions { } [
              good
              override
            ]).kindById.a;
          lazyUnreadSiblingDecl = (unionContributions { } [ good ]).decls.a.x;
          lazyCollisionsSkipsKindById = contribute.collisions [
            {
              name = "ok";
              kindById = 5;
            }
          ];
          nonSetContribution = [
            (builtins.tryEval (unionContributions { } [ 5 ]).decls).success
            (builtins.tryEval
              (unionContributions { } [
                good
                5
              ]).decls.a
            ).success
            (builtins.tryEval (unionContributions { } [ good ]).decls.a).success
            (builtins.tryEval
              (unionContributions { } [
                good
                override
              ]).kindById.a
            ).success
          ];
        };
      expected = {
        nonSetKindById = [
          false
          false
          true
        ];
        goodTwinKindById = "service";
        lazyUnreadSiblingDecl = 1;
        lazyCollisionsSkipsKindById = [ ];
        nonSetContribution = [
          false
          false
          true
          true
        ];
      };
    };
    # ── The content fold RESPECTS the declared order ──
    # Two layers name one node; the later one wins per field, and nothing is refused.
    test-content-follows-the-declared-order = {
      expr = merged.decls.${mkId "host" "web1"};
      expected = {
        tier = "override";
        region = "eu";
      };
    };
    # ARMED: reversing the list must move the answer. Without this the cell above passes on a fold
    # that ignores order entirely.
    test-seed-reversing-the-list-moves-the-content = {
      expr = reversed.decls.${mkId "host" "web1"};
      expected = {
        tier = "base";
        region = "eu";
      };
    };

    # ── The SHAPE union is order-INdependent, asserted at the merged contribution ──
    # Under denotational equality, because the representation concatenates.
    test-shape-is-order-independent-at-the-merged-contribution = {
      expr = asSets merged.parentGraph == asSets reversed.parentGraph;
      expected = true;
    };
    # ARMED: the predicate can tell graphs apart, so the identity above is not a comparison that
    # could not have failed.
    test-seed-a-different-graph-is-not-equal-under-the-same-predicate = {
      expr =
        asSets merged.parentGraph == asSets (
          scope.graph.edge {
            from = "x";
            to = "y";
          }
        );
      expected = false;
    };

    # ── AND THE NODE SET IS ORDER-INDEPENDENT TOO, which is now observable ──
    # This assertion was deferred while the constructor destroyed the declared vertex order: it
    # alphabetised the node set whatever the union did, so a commutative union and an
    # order-destroying one produced identical output and the cell could not fail. The order now
    # survives, so the two halves separate: the SET is invariant, the SEQUENCE is not.
    test-the-node-set-is-invariant-under-contribution-order = {
      expr = builtins.attrNames built.nodes == builtins.attrNames builtReversed.nodes;
      expected = true;
    };
    test-the-vertex-sequence-is-not-invariant-because-it-is-content = {
      expr = built.nodeOrder == builtReversed.nodeOrder;
      expected = false;
    };

    # ── The label refusals, both armed ──
    # ★ THE SEEDED GRAPH IS BUILT FROM DECLARED IDS. An arbitrary `a`→`b` would be refused for
    # UNDECLARED MEMBERSHIP before the label was ever read, and the cell — which asks only whether
    # something threw — would go on passing while saying nothing about the reservation.
    test-a-reserved-label-is-refused = {
      expr = throws (
        unionContributions { } [
          base
          (
            override
            // {
              edgeGraphs = [
                {
                  label = "P";
                  graph = scope.graph.edge {
                    from = (mkId "host" "db1");
                    to = (mkId "env" "prod");
                  };
                }
              ];
            }
          )
        ]
      );
      expected = true;
    };
    test-a-duplicate-label-is-refused = {
      expr = throws (
        unionContributions { } [
          base
          (override // { inherit (base) edgeGraphs; })
        ]
      );
      expected = true;
    };
    # CONTROL for both: an ordinary, distinct label passes in the same run.
    test-control-distinct-ordinary-labels-pass = {
      expr =
        builtins.length
          (unionContributions { } [
            base
            override
          ]).edgeGraphs;
      expected = 2;
    };
    # ★ AND THE COLLISION DIAGNOSTIC CARRIES BOTH CONTRIBUTORS — asserted on the NAMES, because a
    # cell that reads only "it threw" passes just as happily on a refusal that names nothing, which
    # is a state this suite could not otherwise tell apart from the one the design claims.
    test-a-label-collision-names-both-contributors = {
      expr = contribute.collisions [
        base
        (override // { inherit (base) edgeGraphs; })
      ];
      expected = [
        {
          label = "M";
          contributors = [
            "base"
            "override"
          ];
        }
      ];
    };
    # CONTROL: distinct labels are not a collision, so the facts above are not a function that
    # reports one for every pair.
    test-control-distinct-labels-collide-with-nothing = {
      expr = contribute.collisions [
        base
        override
      ];
      expected = [ ];
    };

    # ── `nodes` IS THE DECLARED-MEMBERSHIP CARRIER ──
    # A layer that declares members and nothing else puts them in the node set: membership is a
    # declaration in its own right rather than something only a relation can imply. A declared id no
    # relation contains is a root.
    test-a-declared-vertex-becomes-a-node = {
      expr =
        builtins.attrNames
          (assemble { } [
            {
              name = "solo";
              nodes = [ (mkId "host" "solo") ];
            }
          ]).nodes;
      expected = [ (mkId "host" "solo") ];
    };
    # Two layers declaring one id declare ONE member. Asserted DENOTATIONALLY, because overlay
    # concatenates: a literal list compare would read the duplicate the monoid's idempotence says is
    # not there, and would fail on a correct implementation.
    test-declared-members-union-as-a-set = {
      expr =
        (asSets
          (unionContributions { } [
            membersA
            membersB
          ]).parentGraph
        ).nodes;
      expected = [
        (mkId "host" "a")
        (mkId "host" "b")
        (mkId "host" "shared")
      ];
    };
    # And which layer declared first is not observable in the member set — the same commutative
    # monoid the rest of the shape half rests on, so no ordering rule is owed.
    test-the-declared-member-set-is-order-independent = {
      expr =
        asSets
          (unionContributions { } [
            membersA
            membersB
          ]).parentGraph == asSets
          (unionContributions { } [
            membersB
            membersA
          ]).parentGraph;
      expected = true;
    };
    # At the assembly, where the node ORDER is a list and therefore the one place a duplicate could
    # survive: three nodes, the shared id once, in the order the layers declared it.
    test-the-declared-members-reach-the-assembly-as-one-node-each = {
      expr =
        (assemble { } [
          membersA
          membersB
        ]).nodeOrder;
      expected = [
        (mkId "host" "a")
        (mkId "host" "shared")
        (mkId "host" "b")
      ];
    };

    # ── THE DECLARED-MEMBERSHIP REFUSAL: an edge endpoint no layer declared is REFUSED ──
    # A node an edge merely mentions is not a member. The substrate unions both endpoints of every
    # edge into its node set, so an undeclared endpoint is a node the relation invents and the
    # assembly widens with nothing said.
    test-an-edge-to-an-undeclared-id-is-refused = {
      expr = throws (unionContributions { } [ missingTarget ]);
      expected = true;
    };
    # ★ AND AN EDGE *FROM* AN UNDECLARED ID IS REFUSED THE SAME WAY. The hazard is usually stated of
    # targets, but the node set unions `from` and `to` alike, so a check reading one side would
    # leave the other silently open. This is the cell that tells the total form from the narrow one.
    test-an-edge-from-an-undeclared-id-is-refused = {
      expr = throws (unionContributions { } [ missingSource ]);
      expected = true;
    };
    # CONTROL: the same contribution declaring both endpoints passes, in the same run and through
    # the same predicate. Without it the two refusals above are equally consistent with a union that
    # refuses whatever carries an edge.
    test-control-a-layer-declaring-both-endpoints-passes = {
      expr = throws (unionContributions { } [ selfContained ]);
      expected = false;
    };

    # ★ THE DIAGNOSTIC NAMES THE LAYER, THE LABEL AND THE MISSING ID — asserted on the FACTS the
    # refusal renders, because a cell that reads only "it threw" passes just as happily on a refusal
    # that names nothing, and naming is the whole of what makes this one actionable. Both sides are
    # asserted for the same reason the two cells above exist.
    test-the-refusal-names-the-layer-the-label-and-the-missing-target = {
      expr = contribute.undeclaredEndpoints [ missingTarget ];
      expected = [
        {
          contributor = "selfContained";
          label = "P";
          side = "to";
          id = mkId "host" "b";
        }
      ];
    };
    test-the-refusal-names-the-missing-source-the-same-way = {
      expr = contribute.undeclaredEndpoints [ missingSource ];
      expected = [
        {
          contributor = "selfContained";
          label = "P";
          side = "from";
          id = mkId "host" "a";
        }
      ];
    };

    # ── THE REFUSAL RANGES OVER EVERY EDGE FAMILY A CONTRIBUTION CAN CARRY ──
    # `parentGraph` and `importGraph` travel as graphs rather than as labels, but their edges are
    # edges; asserted on the facts so the LABEL each family is named by is read too, which is what
    # makes this coverage rather than three spellings of one cell.
    test-an-undeclared-endpoint-in-the-import-relation-is-refused = {
      expr = contribute.undeclaredEndpoints [ importer ];
      expected = [
        {
          contributor = "importer";
          label = "I";
          side = "to";
          id = mkId "profile" "shared";
        }
      ];
    };
    test-an-undeclared-endpoint-under-a-custom-label-is-refused = {
      expr = contribute.undeclaredEndpoints [ labeller ];
      expected = [
        {
          contributor = "labeller";
          label = "X";
          side = "to";
          id = mkId "group" "ops";
        }
      ];
    };
    # CONTROLS for both families: the same edges with the missing id declared by another layer read
    # clean, so neither cell above is a function that reports for every contribution.
    test-control-the-import-relation-passes-once-its-target-is-declared = {
      expr = contribute.undeclaredEndpoints [
        importer
        {
          name = "profiles";
          nodes = [ (mkId "profile" "shared") ];
        }
      ];
      expected = [ ];
    };
    test-control-a-custom-label-passes-once-its-target-is-declared = {
      expr = contribute.undeclaredEndpoints [
        labeller
        {
          name = "groups";
          nodes = [ (mkId "group" "ops") ];
        }
      ];
      expected = [ ];
    };

    # ── A CROSS-CONTRIBUTION REFERENCE IS LEGAL: the union is GLOBAL ──
    # One layer declares a member and another relates it. The refusal attributes to the layer that
    # carried the edge, which is a different question from whose declaration satisfies it.
    test-a-layer-may-relate-what-another-layer-declared = {
      expr = throws (
        unionContributions { } [
          declarer
          referrer
        ]
      );
      expected = false;
    };
    # And that legality is not an artefact of the declaring layer coming first.
    test-the-cross-contribution-reference-holds-in-either-order = {
      expr = throws (
        unionContributions { } [
          referrer
          declarer
        ]
      );
      expected = false;
    };
    # ARMED: the referrer ALONE is refused, so the two cells above are not passing on a check that
    # never looks at the endpoint.
    test-seed-the-referrer-alone-is-refused = {
      expr = throws (unionContributions { } [ referrer ]);
      expected = true;
    };

    # ── ONLY `nodes` DECLARES: A GRAPH-BORNE VERTEX IS PRESENCE, NOT DECLARATION ──
    # A layer can put an id into a graph with `scope.graph.node`, and the substrate's node set absorbs
    # it — which is precisely why it cannot count as a declaration here: reading it as one would
    # make the refusal agree with every edge it was written to refuse, since the union puts every
    # mentioned endpoint into the vertex set by construction.
    test-a-graph-borne-vertex-does-not-declare-membership = {
      expr = contribute.undeclaredEndpoints [ graphBorne ];
      expected = [
        {
          contributor = "graphBorne";
          label = "P";
          side = "from";
          id = mkId "host" "a";
        }
      ];
    };
    # CONTROL: the same id moved into `nodes` declares it, over the same graph and in the same
    # run — so the cell above reads the DECLARATION and not the id.
    test-control-the-same-id-in-vertices-does-declare-it = {
      expr = contribute.undeclaredEndpoints [
        (
          graphBorne
          // {
            nodes = [
              (mkId "host" "a")
              (mkId "host" "b")
            ];
          }
        )
      ];
      expected = [ ];
    };

    # ── THE REFUSAL DOES NOT RIDE THE SUBSTRATE'S `strict` KNOB ──
    # `strict` governs when the SUBSTRATE validates containment; this is the protocol's own boundary
    # property, and a soundness refusal an evaluation-order knob could switch off is the silence the
    # refusal exists to close.
    test-strict-false-does-not-disable-the-membership-refusal = {
      expr = throws (assemble { strict = false; } [ missingTarget ]);
      expected = true;
    };
    # CONTROL: `strict = false` is a live setting that assembles, so the cell above is not passing
    # on a knob that refuses everything.
    test-control-strict-false-assembles-a-declared-contribution = {
      expr = (assemble { strict = false; } [ selfContained ]).nodeOrder;
      expected = [
        (mkId "host" "a")
        (mkId "host" "b")
      ];
    };
    # ★ AND THE REFUSAL IS NOT A PROPERTY OF WHICH KEY A CALLER READS. Bound to `parentGraph` alone
    # it would be one, and a consumer reading only the content half would receive a union built over
    # edges naming nodes nobody declared. The cell reads `decls`, which the offending edge does not
    # appear in at all.
    test-reading-only-the-content-half-is-refused-too = {
      expr = throws (unionContributions { } [ missingTarget ]).decls;
      expected = true;
    };
    # CONTROL: the same read on a declared union answers rather than throwing.
    test-control-reading-the-content-half-of-a-declared-union-passes = {
      expr = throws (unionContributions { } [ selfContained ]).decls;
      expected = false;
    };
    # CONTROL against over-refusal, on the suite's own working pair: a clean assembly — including
    # its cross-contribution reference — has no undeclared endpoints at all.
    test-control-a-clean-assembly-has-no-undeclared-endpoints = {
      expr = contribute.undeclaredEndpoints [
        base
        override
      ];
      expected = [ ];
    };

    # ── THE SAME REFUSAL OVER THE CONTENT KEYS: a `decls`/`kindById` entry for an id no layer
    # declared is REFUSED ──
    # Content invents a node by the same construction an edge does: the constructor derives its node
    # set from the content records as well as from the graph, so an entry for an undeclared id
    # widens the assembly with nothing said. Both families are asserted because the class is "a
    # content key naming an undeclared id", and a suite that seeds one record is a suite about that
    # record.
    test-a-decls-entry-for-an-undeclared-id-is-refused = {
      expr = throws (unionContributions { } [ ghostDecl ]);
      expected = true;
    };
    test-a-types-entry-for-an-undeclared-id-is-refused = {
      expr = throws (unionContributions { } [ phantomType ]);
      expected = true;
    };
    # CONTROL: the same contribution with content for its DECLARED member passes, in the same run
    # and through the same predicate. Without it the two refusals above are equally consistent with
    # a union that refuses whatever carries content at all.
    test-control-content-for-a-declared-member-passes = {
      expr = throws (unionContributions { } [ contentDeclared ]);
      expected = false;
    };

    # ★ THE DIAGNOSTIC NAMES THE LAYER, THE FAMILY AND THE MISSING ID — asserted on the FACTS, for
    # the reason the endpoint cells are: one that reads only "it threw" passes just as happily on a
    # refusal that names nothing, and here the FAMILY is what tells a caller which of the two
    # records to open.
    test-the-refusal-names-the-layer-the-family-and-the-missing-decls-id = {
      expr = contribute.undeclaredContentKeys [ ghostDecl ];
      expected = [
        {
          contributor = "contentDeclared";
          family = "decls";
          id = mkId "host" "ghost";
        }
      ];
    };
    test-the-refusal-names-the-types-family-the-same-way = {
      expr = contribute.undeclaredContentKeys [ phantomType ];
      expected = [
        {
          contributor = "contentDeclared";
          family = "kindById";
          id = mkId "host" "phantom";
        }
      ];
    };

    # ★ THE MEASURED SHAPE THIS HALF CLOSES, asserted as the ASSEMBLY rather than as facts because
    # what was wrong was the assembly WIDENING: this contribution evaluated green and its
    # `nodeOrder` was `["host:a", "host:GHOST", "host:PHANTOM"]` — two nodes nobody declared,
    # admitted through the front door on a green run.
    test-content-borne-ghost-nodes-no-longer-reach-the-assembly = {
      expr = throws (assemble { } [ contentBorneGhosts ]);
      expected = true;
    };

    # ── CROSS-CONTRIBUTION CONTENT IS LEGAL: the union is GLOBAL on this half too ──
    test-a-layer-may-supply-content-for-what-another-layer-declared = {
      expr = throws (
        unionContributions { } [
          memberOwner
          contentSupplier
        ]
      );
      expected = false;
    };
    # And that legality is not an artefact of the declaring layer coming first.
    test-the-cross-contribution-content-holds-in-either-order = {
      expr = throws (
        unionContributions { } [
          contentSupplier
          memberOwner
        ]
      );
      expected = false;
    };
    # ARMED: the supplier ALONE is refused, so the two cells above are not passing on a check that
    # never looks at a content key.
    test-seed-the-content-supplier-alone-is-refused = {
      expr = throws (unionContributions { } [ contentSupplier ]);
      expected = true;
    };

    # ── THE CONTENT-KEY REFUSAL DOES NOT RIDE `strict` EITHER ──
    # Same ground as the endpoint half: `strict` governs when the SUBSTRATE validates containment,
    # and a soundness refusal an evaluation-order knob can switch off is the silence it exists to
    # close.
    test-strict-false-does-not-disable-the-content-key-refusal = {
      expr = throws (assemble { strict = false; } [ ghostDecl ]);
      expected = true;
    };
    # CONTROL: `strict = false` assembles the same contribution's DECLARED content, so the cell
    # above is not passing on a knob that refuses everything carrying content.
    test-control-strict-false-assembles-declared-content = {
      expr =
        (assemble {
          kinds = hostKinds;
          strict = false;
        } [ contentDeclared ]).nodeOrder;
      expected = [ (mkId "host" "a") ];
    };

    # ★ AND IT IS NOT A PROPERTY OF WHICH KEY A CALLER READS — the mirror of the endpoint cell that
    # reads `decls`. This one reads `parentGraph`, the half the offending entry does not appear in
    # at all, so a guard bound to the content keys alone would let it through.
    test-reading-only-the-shape-half-is-refused-for-a-content-key-too = {
      expr = throws (unionContributions { } [ ghostDecl ]).parentGraph;
      expected = true;
    };
    # CONTROL: the same read on a declared union answers rather than throwing.
    test-control-reading-the-shape-half-of-a-declared-union-passes = {
      expr = throws (unionContributions { } [ contentDeclared ]).parentGraph;
      expected = false;
    };
    # CONTROL against over-refusal on the suite's own working pair, whose `decls` and `kindById` are
    # themselves cross-contribution: no undeclared content keys at all.
    test-control-a-clean-assembly-has-no-undeclared-content-keys = {
      expr = contribute.undeclaredContentKeys [
        base
        override
      ];
      expected = [ ];
    };

    # ── `kindById` IS A KEY THE PROTOCOL CAN NOW HONOUR, BECAUSE `kinds` ROUTES THROUGH ──
    # The record declares itself TOTAL over seven keys, `kindById` among them, and a key accepted at
    # the boundary and killed one layer down is the same silence that totality exists to close,
    # entered from inside. `kinds` is the assembly's parameter — the framework's VOCABULARY, one per
    # assembly — and `kindById` is the per-node FACT a layer declares in it.
    test-a-declared-kind-reaches-the-assembled-node = {
      expr =
        (assemble { kinds = hostKinds; } [
          {
            name = "L";
            nodes = [ (mkId "host" "a") ];
            kindById.${mkId "host" "a"} = "host";
          }
        ]).nodes.${mkId "host" "a"}.kind;
      expected = "host";
    };
    # ★ AND THE REFUSAL IS NOT TRADED AWAY FOR IT. Omitting the registry while declaring a kind is
    # still refused, so routing the argument introduces no silence of its own — which is the
    # property that would have been lost had `kinds` defaulted to an empty registry instead of null.
    test-a-declared-kind-without-a-registry-is-still-refused = {
      expr = throws (
        assemble { } [
          {
            name = "L";
            nodes = [ (mkId "host" "a") ];
            kindById.${mkId "host" "a"} = "host";
          }
        ]
      );
      expected = true;
    };
    # And the vocabulary BINDS: a spelling the registry does not carry is refused even though a
    # registry was supplied, so the cell above is not passing on "any registry will do".
    test-an-unregistered-kind-is-refused-against-the-supplied-registry = {
      expr = throws (
        assemble { kinds = hostKinds; } [
          {
            name = "L";
            nodes = [ (mkId "host" "a") ];
            kindById.${mkId "host" "a"} = "typo";
          }
        ]
      );
      expected = true;
    };
    # ★ THE VOCABULARY IS NOT AN EIGHTH CONTRIBUTION KEY, and this is where that is asserted rather
    # than assumed: offered ON a contribution it is refused by name against the same seven. The
    # totality claim the protocol publishes is unchanged by the routing.
    test-kinds-offered-as-a-contribution-key-is-still-refused = {
      expr = throws (
        unionContributions { } [
          {
            name = "L";
            nodes = [ (mkId "host" "a") ];
            kinds = hostKinds;
          }
        ]
      );
      expected = true;
    };

    # ── AN ID NO LAYER CONTRIBUTED A VALUE FOR IS ABSENT, NOT PRESENT AND EMPTY ──
    # `null` means "this layer does not contribute", so an id whose every entry is null has NO
    # layers — and folding the empty layer list once answered `{ }`, a value. The substrate keeps
    # `{ }` and reads it as a declared kind, so the author was told they had declared a kind named
    # `{ }` when they had declared none. Asserted over BOTH content families, because the defect was
    # the fold's and not `kindById`': a `kindById`-shaped patch would leave `decls` minting the same
    # present-empty out of an absence.
    test-an-all-null-types-entry-leaves-the-folded-record = {
      expr =
        (unionContributions { } [
          {
            name = "L";
            nodes = [ (mkId "host" "a") ];
            kindById.${mkId "host" "a"} = null;
          }
        ]).kindById;
      expected = { };
    };
    test-an-all-null-decls-entry-leaves-the-folded-record = {
      expr =
        (unionContributions { } [
          {
            name = "L";
            nodes = [ (mkId "host" "a") ];
            decls.${mkId "host" "a"} = null;
          }
        ]).decls;
      expected = { };
    };
    # ★ AND THE ASSEMBLY IS THE REASON THE FOLD WAS REPAIRED: the all-null contribution now
    # assembles, with the node's kind reading `null` — declared absent rather than declared `{ }` —
    # and it does so with NO registry, because there is no kind in it to register.
    test-an-all-null-types-contribution-assembles-with-no-registry = {
      expr =
        (assemble { } [
          {
            name = "L";
            nodes = [ (mkId "host" "a") ];
            kindById.${mkId "host" "a"} = null;
          }
        ]).nodes.${mkId "host" "a"}.kind;
      expected = null;
    };
    # CONTROL against the repair weakening the membership refusal: a null `kindById` entry for an id no
    # layer declared is still refused. The check ranges over the RAW contributions, before anything
    # reaches the fold, so dropping an empty-layer id cannot make a node vanish — an id known only
    # from a content key never reaches the constructor to be dropped.
    test-a-null-types-entry-for-an-undeclared-id-is-still-refused = {
      expr = throws (
        assemble { } [
          {
            name = "L";
            nodes = [ (mkId "host" "a") ];
            kindById.${mkId "host" "ghost"} = null;
          }
        ]
      );
      expected = true;
    };

    # ── THE TWO PATHS ANSWER THE SAME THING ──
    # This is the cell the routing exists for. A framework that wants kinded nodes had to abandon
    # the protocol and call the constructor itself, which is the duplication this library exists to
    # remove; the claim is that it no longer has to, and the claim is an EQUALITY over whole records
    # rather than a sentence about a signature.
    test-the-toolkit-path-and-the-direct-path-assemble-the-same-record = {
      expr = (directly corpusTypes) == (throughTheProtocol corpusTypes);
      expected = true;
    };
    # ★ NEGATIVE CONTROL, ON THE SAME COMPARATOR: change ONE node's kind on one side and the
    # equality reads false. Without it the cell above passes on any comparator that says true.
    test-seed-the-two-path-comparator-fires-on-one-changed-kind = {
      expr = (directly corpusTypes) == (throughTheProtocol (corpusTypes // { damask = "bobbin"; }));
      expected = false;
    };
    # The node order both paths publish, stated so the equality above cannot be satisfied by two
    # sides that are equally empty.
    test-the-toolkit-path-publishes-the-declared-node-order = {
      expr = (throughTheProtocol corpusTypes).nodeOrder;
      expected = corpusIds;
    };

    # ── THE THIRD CHANNEL: an ISOLATED GRAPH VERTEX no layer declared is REFUSED ──
    # The substrate absorbs a graph's nodes whether or not any edge holds of them, so a lone
    # vertex overlaid into a contributed graph invents a node exactly as an undeclared endpoint or
    # content key does. Asserted over all three graph families, because the class is "a contributed
    # graph's vertex set" and the families are three different carriers of it.
    test-an-isolated-vertex-in-the-containment-graph-is-refused = {
      expr = throws (unionContributions { } [ stowawayParent ]);
      expected = true;
    };
    test-an-isolated-vertex-in-the-import-graph-is-refused = {
      expr = throws (unionContributions { } [ stowawayImport ]);
      expected = true;
    };
    test-an-isolated-vertex-under-a-custom-label-is-refused = {
      expr = throws (unionContributions { } [ stowawayLabelled ]);
      expected = true;
    };

    # ★ THE DIAGNOSTIC NAMES THE LAYER, THE GRAPH IT ARRIVED IN AND THE MISSING ID — asserted on the
    # FACTS for the reason the other two channels are, and over all three families so the LABEL each
    # graph is named by is read too rather than three spellings of one cell.
    test-the-refusal-names-the-layer-the-graph-and-the-isolated-id = {
      expr = contribute.undeclaredGraphVertices [ stowawayParent ];
      expected = [
        {
          contributor = "stowawayParent";
          label = "P";
          id = mkId "host" "stowaway";
        }
      ];
    };
    test-the-refusal-names-the-import-graph-the-same-way = {
      expr = contribute.undeclaredGraphVertices [ stowawayImport ];
      expected = [
        {
          contributor = "stowawayImport";
          label = "I";
          id = mkId "profile" "stowaway";
        }
      ];
    };
    test-the-refusal-names-a-custom-labelled-graph-the-same-way = {
      expr = contribute.undeclaredGraphVertices [ stowawayLabelled ];
      expected = [
        {
          contributor = "stowawayLabelled";
          label = "S";
          id = mkId "group" "stowaway";
        }
      ];
    };

    # ★ CHECKING THE VERTEX SET DOES NOT MAKE IT A DECLARATION, and this is the cell that says so:
    # the SAME contribution with the same graph, the stowaway now declared, reads clean. So the
    # refusal reads the DECLARATION and not the shape — `scope.graph.node` stays a legitimate way to
    # carry a root, provided some layer declares the id.
    test-control-a-declared-isolated-vertex-passes = {
      expr = contribute.undeclaredGraphVertices [
        (
          stowawayParent
          // {
            nodes = [
              (mkId "host" "a")
              (mkId "host" "stowaway")
            ];
          }
        )
      ];
      expected = [ ];
    };
    # And the declaration may come from ANOTHER layer, because the union is global on this channel
    # too — the same cross-contribution legality the other two channels carry.
    test-control-a-stowaway-passes-once-another-layer-declares-it = {
      expr = contribute.undeclaredGraphVertices [
        stowawayParent
        {
          name = "hosts";
          nodes = [ (mkId "host" "stowaway") ];
        }
      ];
      expected = [ ];
    };

    # ★ THE TWO SHAPE CHANNELS PARTITION, and the subtraction that makes them do so is load-bearing
    # rather than tidy: the substrate's `edge` puts BOTH endpoints into the graph's vertex set, so a
    # vertex scan without it would report every undeclared endpoint a SECOND time, under a finding
    # calling an id "isolated" that has an edge on it. The absence and its control are asserted in
    # ONE cell so the absence cannot pass by the predicate being dead.
    test-the-two-shape-channels-partition-an-undeclared-endpoint = {
      expr = {
        asIsolatedVertex = contribute.undeclaredGraphVertices [ missingTarget ];
        asEndpoint = map (f: f.id) (contribute.undeclaredEndpoints [ missingTarget ]);
      };
      expected = {
        asIsolatedVertex = [ ];
        asEndpoint = [ (mkId "host" "b") ];
      };
    };

    # ── THE ISOLATED-VERTEX REFUSAL DOES NOT RIDE `strict` EITHER ──
    test-strict-false-does-not-disable-the-isolated-vertex-refusal = {
      expr = throws (assemble { strict = false; } [ stowawayParent ]);
      expected = true;
    };
    # CONTROL: `strict = false` assembles the same graph once the vertex is declared, so the cell
    # above is not passing on a knob that refuses every lone vertex.
    test-control-strict-false-assembles-a-declared-isolated-vertex = {
      expr =
        builtins.sort builtins.lessThan
          (assemble { strict = false; } [
            (
              stowawayParent
              // {
                nodes = [
                  (mkId "host" "a")
                  (mkId "host" "stowaway")
                ];
              }
            )
          ]).nodeOrder;
      expected = [
        (mkId "host" "a")
        (mkId "host" "stowaway")
      ];
    };

    # ★ AND IT IS NOT A PROPERTY OF WHICH KEY A CALLER READS. The cell reads `decls`, which a
    # contribution carrying only a stowaway vertex does not populate at all.
    test-reading-only-the-content-half-is-refused-for-a-stowaway-too = {
      expr = throws (unionContributions { } [ stowawayParent ]).decls;
      expected = true;
    };
    # CONTROL against over-refusal, on the suite's own working pair PLUS `total` — whose
    # `parentGraph` is a genuinely isolated `scope.graph.node` over an id it declares. The working pair
    # alone would not arm this cell: its graphs are all edges, so the endpoint subtraction empties
    # the scan before the declaration is ever consulted, and a check that refused every declared
    # lone vertex would still read clean here. `total` is what makes the absence load-bearing.
    test-control-a-clean-assembly-has-no-undeclared-isolated-vertices = {
      expr = contribute.undeclaredGraphVertices [
        base
        override
        total
      ];
      expected = [ ];
    };

    # ── THE RECORD IS TOTAL: a key the protocol does not carry is REFUSED, never dropped ──
    # Two surface forms, because the class is "a key this protocol does not carry" and a cell that
    # only ever sees one spelling of it is a cell about that spelling. A dropped key is the silent
    # failure this library exists to not have: the layer's content vanishes and the run stays green.
    test-an-unheard-of-key-is-refused-rather-than-dropped = {
      expr = throws (unionContributions { } [ (base // { attrs = { }; }) ]);
      expected = true;
    };
    test-a-one-character-misspelling-of-a-known-key-is-refused = {
      expr = throws (
        unionContributions { } [
          (builtins.removeAttrs base [ "decls" ] // { decl = base.decls; })
        ]
      );
      expected = true;
    };
    # CONTROL: a contribution carrying EVERY key the record has passes, in the same run and through
    # the same predicate. Without it the three refusals above are equally consistent with a
    # constructor that refuses whatever it is handed.
    test-control-a-contribution-carrying-every-key-passes = {
      expr = throws (unionContributions { } [ total ]);
      expected = false;
    };

    # ── THE NAME IS REQUIRED, because every refusal this protocol makes is stated in it ──
    test-a-contribution-without-a-name-is-refused = {
      expr = throws (unionContributions { } [ (builtins.removeAttrs base [ "name" ]) ]);
      expected = true;
    };
    # An EMPTY name is refused too, and not defaulted: it is writable, it reads like a declaration,
    # and it names nothing — so it degrades the naming property exactly as an absent one does.
    test-an-empty-name-is-refused = {
      expr = throws (unionContributions { } [ (base // { name = ""; }) ]);
      expected = true;
    };

    # ── The identifier convention addresses rather than disambiguates ──
    # Two layers naming one node land on it: one node, contributions from both.
    test-two-layers-naming-one-node-co-contribute = {
      expr = builtins.length (
        builtins.filter (id: id == mkId "host" "web1") (builtins.attrNames built.nodes)
      );
      expected = 1;
    };
    test-parseId-refuses-a-bare-name = {
      expr = throws (genAssemble.parseId "web1");
      expected = true;
    };
    # An empty half is a plausible-looking half: the separator is there and the record comes back
    # well-formed, addressing nothing. Both sides, because they fail through different halves.
    test-parseId-refuses-an-empty-type = {
      expr = throws (genAssemble.parseId ":web1");
      expected = true;
    };
    test-parseId-refuses-an-empty-name = {
      expr = throws (genAssemble.parseId "host:");
      expected = true;
    };
    test-control-parseId-reads-a-conventional-id = {
      expr = genAssemble.parseId (mkId "host" "web1");
      expected = {
        type = "host";
        name = "web1";
      };
    };
    # CONTROL against over-refusal: a name that CONTAINS the separator is not a degenerate half, and
    # only the first field is the type.
    test-control-parseId-keeps-a-separator-inside-the-name = {
      expr = genAssemble.parseId (mkId "host" "web1:extra");
      expected = {
        type = "host";
        name = "web1:extra";
      };
    };

    # ── The structural boilerplate is supplied under the names the evaluator READS ──
    test-structural-decls-carry-the-read-names = {
      expr = builtins.attrNames (structuralDecls built.nodes);
      expected = [
        "children"
        "imports"
      ];
    };
    # And the child relation answers, over the assembled node set.
    test-children-answers-over-the-assembled-nodes = {
      expr = builtins.attrNames ((structuralDecls built.nodes).children null (mkId "env" "prod"));
      expected = [
        (mkId "host" "db1")
        (mkId "host" "web1")
      ];
    };

    # ── The precondition refusal, ARMED against a real unmet pin ──
    # `genAssembleUnmet` is this library over a substrate pinned one commit before the declared
    # vertex order landed. Without an arm that genuinely fails, a green precondition oracle tells a
    # consumer nothing.
    test-an-unmet-substrate-is-refused-by-name = {
      expr = throws (genAssembleUnmet.assemble { } [ base ]);
      expected = true;
    };
    test-control-the-met-substrate-assembles = {
      expr = builtins.isAttrs built.nodes;
      expected = true;
    };
    # The refusal names WHICH properties failed, so a consumer knows which pin to move — and the
    # list is exact rather than a count, because a count cannot tell one failing property from
    # another and this cell exists to say which.
    test-the-unmet-substrate-names-the-failing-properties = {
      expr = map (c: c.record) (builtins.filter (c: !c.met) genAssembleUnmet.substratePreconditions);
      expected = [ "publishes-mkRoots" ];
    };
    # ★ And the checks that pin cannot ANSWER are not reported as failures. On that substrate the
    # other two properties were in fact repaired; probing them through a constructor that is not
    # there would report two live defects that are not live, so the entry check gates them and the
    # reading is the entry alone.
    test-an-unevaluable-probe-is-not-reported-as-a-failing-property = {
      expr = map (c: c.record) genAssembleUnmet.substratePreconditions;
      expected = [ "publishes-mkRoots" ];
    };
    # CONTROL: on the met substrate all four are read and all four hold.
    test-control-the-met-substrate-reads-every-check = {
      expr = map (c: c.record) genAssemble.substratePreconditions;
      expected = [
        "publishes-mkRoots"
        "imports-is-structural"
        "reserved-label-refused"
        "declared-order-survives"
      ];
    };
    test-control-the-met-substrate-has-no-unmet-precondition = {
      expr = builtins.filter (c: !c.met) genAssemble.substratePreconditions;
      expected = [ ];
    };

    # ── ADR-0014: no flat name means two different things ──
    test-no-flat-name-collides-with-the-substrate = {
      expr = builtins.filter (n: builtins.elem n (builtins.attrNames scope)) (
        builtins.attrNames genAssemble
      );
      expected = [ ];
    };
    # ARMED: the predicate finds a collision when there is one — `children` is published by the
    # substrate and would collide if the boilerplate were exported flat.
    test-seed-the-collision-predicate-fires-on-a-known-shared-name = {
      expr = builtins.elem "children" (builtins.attrNames scope);
      expected = true;
    };
  };
}
