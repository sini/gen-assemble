# THE CONTRIBUTION PROTOCOL AND ITS UNION POINT.
#
# A contribution is what one layer hands over: some graph shape, some labelled dimensions, and some
# content. The union combines a LIST of them into the single argument the constructor takes. Every
# framework that assembles a node set from several sources otherwise writes this, and writes it the
# same way, which is the whole reason it lives here rather than in each of them.
#
# ★ TWO HALVES, GOVERNED DIFFERENTLY, AND READING THEM AS ONE OPERATION IS THE DESIGN ERROR THIS
# LIBRARY EXISTS TO NOT MAKE.
#
#   SHAPE — the graphs — combines by COMMUTATIVE UNION. Mokhov 2017's monoid: overlay is
#   commutative, associative and idempotent, so which layer went first cannot change the node set or
#   the edge relations. A boundary mark is structural, and shape must not depend on arrival.
#
#   CONTENT — `decls`, `kindById`, and the VERTEX SEQUENCE — arrives as an ORDERED list and folds by
#   POSITIONAL AUTHORITY. The substrate's fold is an ordered fold with no strength lattice, and an
#   ordered contribution list is plain data. So two layers contributing `decls` for one node is NOT
#   an error: they are handed over in the declared order and the fold settles them.
#
# ★ THE VERTEX SEQUENCE IS CONTENT, and that classification is what makes this protocol compose with
# the constructor's published order. The sequence is derived from graph-shaped inputs but it is
# carried like content: it rides this ordered list, exactly as `decls` and `kindById` do. Permuting the
# list moves the sequence while leaving the node set and every node value untouched — which is why
# the commutative-union ruling above stands unchanged.
#
# ★ THE ORDER IS A PARAMETER OF THE ASSEMBLY, never derived from a kind hierarchy. Deriving it from
# global → class → host → user would re-import the topology the agnosticism law forbids. It must
# also be invariant under presentation order; that obligation belongs to whoever builds the list.
#
# ★ THE CONTRIBUTION RECORD IS TOTAL, AND A KEY THE PROTOCOL DOES NOT CARRY IS REFUSED BY NAME. A
# constructor that reads the keys it knows and drops the rest cannot enforce the shape it publishes:
# the drop is silent, so a caller who mistypes a field, or who offers one the protocol does not
# carry, gets an empty result and a green evaluation — a layer's content vanishing with nothing
# said, entered through the front door. The refusal is therefore a property of the CONSTRUCTOR and
# not of a later scan, so the bad intermediate never forms.
#
# ★ MEMBERSHIP IS DECLARED, AND IT IS ITS OWN HALF OF THE SHAPE. A contribution's `nodes` are the
# ids that layer declares to be members of the assembly, whether or not any relation holds of them.
# They combine by the same commutative union as every other piece of shape — one isolated vertex per
# id, overlaid — so the declared member set across contributions is a SET UNION with no ordering
# rule required.
#
# ★ AND `nodes` IS THE ONLY THING THAT SAYS WHICH NODES EXIST. EVERY ID A CONTRIBUTION NAMES IS
# CHECKED AGAINST THE DECLARED MEMBER UNION AT THIS BOUNDARY, UNCONDITIONALLY, OVER ALL THREE
# CHANNELS BY WHICH AN ID CAN REACH THE ASSEMBLY:
#
#   EDGE ENDPOINTS   — both sides of every edge of every family (`parentGraph` under `P`,
#                      `importGraph` under `I`, and each `edgeGraphs` label).
#   GRAPH VERTICES   — the ISOLATED members of every contributed graph's vertex set, meaning those
#                      no edge touches; the endpoints are the channel above and are subtracted, so
#                      the two partition instead of double-reporting one id.
#   CONTENT KEYS     — every key of `decls` and of `kindById`.
#
# Those three exhaust what the constructor reads to build its node set, which is what makes the
# universal above a PROPERTY OF THIS BOUNDARY rather than an aspiration. Each is armed in CI against
# a seed that fires it alone. A node a contribution merely MENTIONS is not thereby a member, and the
# difference is invisible downstream — an id nobody declared INVENTS that node and the assembly
# widens with nothing said. All three were measured doing exactly that, on green evaluations, before
# each was closed; none is an argument from analogy with the others.
#
# ★ A MENTION IS NOT A DECLARATION, AND CHECKING THE VERTEX SET DOES NOT MAKE IT ONE. The two
# readings are what let both halves hold at once. To DECLARE is to say a node is a member, and
# `nodes` remains the only key that does it: reading a graph's vertex set as a declaration would
# make this check agree with every edge it was written to refuse, since the substrate's `edge` puts
# both of its endpoints into that vertex set. Reading it instead as a MENTION THAT MUST BE BACKED BY
# A DECLARATION closes the channel and leaves the declaring key sole. The consequence is taken with
# eyes open: `parentGraph = scope.graph.node id` for an id no layer declared is a REFUSAL, and the fix
# is to declare the id in some contribution's `nodes`.
{
  prelude,
  scope,
  algebra,
}:
let
  reserved = [
    {
      label = "P";
      relation = "the containment relation, which travels as a contribution's `parentGraph`";
    }
    {
      label = "I";
      relation = "the import relation, which travels as a contribution's `importGraph`";
    }
  ];

  # The whole of what a contribution may carry. `parentGraph` and `importGraph` are GRAPHS, not
  # labels — the relations they carry are the substrate's own, and a layer contributes to them by
  # handing over a graph that the union overlays commutatively. The LABEL space is what the
  # reservation below closes, and the two are different things: refusing the label `P` does not stop
  # a layer contributing containment, it stops a layer smuggling containment in under a name the
  # substrate privileges, where it would displace what another layer declared.
  #
  # `nodes` is the DECLARED-MEMBERSHIP CARRIER: the ids a contribution declares to be members of
  # the assembly, independent of any relation holding of them. It is a list of ids and not a graph
  # because membership is what a layer knows about itself — a layer enumerates what it brings, and
  # whether anything contains it is a separate declaration another layer may make.
  contributionKeys = [
    "name"
    "nodes"
    "parentGraph"
    "importGraph"
    "edgeGraphs"
    "decls"
    "kindById"
  ];

  # THE VALIDATING CONSTRUCTOR. It refuses rather than repairs, and it refuses at the point of
  # construction, which is what keeps a contribution the protocol cannot honour from ever existing.
  #
  # ★ THE NAME IS REQUIRED, AND IT IS CHECKED FIRST BECAUSE EVERY OTHER REFUSAL IS STATED IN IT. A
  # defaulted name silently converts "the refusal names both contributors" into a constant, so that
  # property survives only if a contribution cannot exist without a name to be named by. An EMPTY
  # name is refused on the same ground and not defaulted: it is writable, it reads like a
  # declaration, and it names nothing — the naming property degrades exactly as it does when the
  # field is absent, which is the shape a defaulted emptiness always has.
  #
  # ★ A CONTRIBUTION WITH NO NAME IS REFUSED BY ITS POSITION, a coordinate this protocol already
  # carries rather than one invented for the diagnostic: the contribution list is ORDERED and
  # content folds by positional authority, so a position is a fact about the assembly the caller
  # declared and can act on.
  normalise =
    position: c:
    if !(builtins.isAttrs c) then
      throw "gen-assemble: contribution at index ${toString position} requires a set"
    else
      let
        unknown = builtins.attrNames (builtins.removeAttrs c contributionKeys);
        decls = c.decls or { };
        kindById = c.kindById or { };
      in
      if !(c ? name) then
        throw "gen-assemble: the contribution at index ${toString position} of the list offers no `name`, and the keys it does offer are ${builtins.toJSON (builtins.attrNames c)}. Every refusal this protocol makes names the contributions it is about, because \"some layer\" is not actionable — so a contribution that cannot be named is refused before it can degrade one."
      else if c.name == "" then
        throw "gen-assemble: the contribution at index ${toString position} of the list offers an EMPTY `name`. An empty name is writable and it names nothing, so it carries a refusal's actionability away exactly as an absent one does while reading like a declaration."
      else if unknown != [ ] then
        throw "gen-assemble: the contribution `${c.name}` offers ${builtins.toJSON unknown}, which this protocol does not carry. The record is total over ${builtins.toJSON contributionKeys}, and an unknown key is refused here rather than dropped, because a dropped key is a layer's content vanishing with nothing said."
      else
        {
          inherit (c) name;
          nodes = c.nodes or [ ];
          parentGraph = c.parentGraph or scope.graph.empty;
          importGraph = c.importGraph or scope.graph.empty;
          edgeGraphs = c.edgeGraphs or [ ];
          decls =
            if builtins.isAttrs decls then
              decls
            else
              throw "gen-assemble: contribution `${c.name}` requires a set for decls";
          kindById =
            if builtins.isAttrs kindById then
              kindById
            else
              throw "gen-assemble: contribution `${c.name}` requires a set for kindById";
        };

  # THE DECLARED MEMBER SET, CARRIED INTO THE SHAPE. One isolated vertex per declared id, overlaid —
  # so combining the declarations of several layers IS the graph monoid's own overlay, and the SET
  # UNION the protocol wants across contributions needs no rule of its own: overlay is commutative,
  # associative and idempotent, so which layer declared a member first is not observable and two
  # layers declaring one id declare one member. A member no relation contains is a root, which is
  # already what an isolated vertex means to the constructor.
  #
  # ★ THIS CARRIES MEMBERSHIP; THE REFUSAL BELOW CHECKS IT, AND THE TWO DIRECTIONS ARE NOT
  # SYMMETRIC. A declared id that no relation mentions is fine — that is a root, and enumerating
  # what a layer brings without relating it is what the key is for. An edge endpoint that no
  # contribution declared is refused.
  declaredMembers = c: scope.graph.overlays (map scope.graph.node c.nodes);

  # THE DECLARED MEMBER UNION AS A LOOKUP TABLE. Membership is a set question asked once per edge
  # endpoint, so the union is indexed rather than searched: scanning a list per endpoint would make
  # the check quadratic in the assembly, and the assemblies this protocol is sized for carry
  # thousands of nodes and thousands of edges.
  declaredIndex =
    cs:
    builtins.listToAttrs (
      prelude.concatMap (
        c:
        map (id: {
          name = id;
          value = true;
        }) c.nodes
      ) cs
    );

  # EVERY RELATION A CONTRIBUTION CARRIES, UNDER THE LABEL THE DIAGNOSTIC HAS TO NAME IT BY.
  # Containment and import travel as GRAPHS rather than as labels, but their edges are edges, and
  # the refusal ranges over an edge rather than over a label space — so they are named here by the
  # labels the substrate privileges them under, which is what a reader will find them by.
  relationsOf =
    c:
    [
      {
        label = "P";
        graph = c.parentGraph;
      }
      {
        label = "I";
        graph = c.importGraph;
      }
    ]
    ++ c.edgeGraphs;

  # THE UNDECLARED-ENDPOINT FACTS AS DATA, rendered by the refusal rather than computed inside it,
  # on the same ground as the collision facts below.
  #
  # ★ BOTH ENDPOINTS ARE READ, and that is the honest total form rather than a widening of a narrow
  # one. The hazard is usually stated of targets — an edge pointing at an id nobody declared invents
  # it — but an edge FROM an undeclared id invents it by the identical construction, since the node
  # set unions `from` and `to` alike. A check reading one side would leave the other silently open,
  # which is the same defect entered from the other end.
  #
  # ★ THE UNION IS GLOBAL AND THE ATTRIBUTION IS PER CONTRIBUTION. A cross-contribution reference is
  # legal — one layer declares a member, another relates it — so an endpoint is tested against what
  # EVERY layer declared, while the finding names the layer whose contribution carried the offending
  # edge, because that is the text that has to change.
  undeclaredEndpointsOf =
    cs:
    let
      declared = declaredIndex cs;
      undeclaredSide =
        c: r: side: id:
        prelude.optional (!(builtins.hasAttr id declared)) {
          contributor = c.name;
          inherit (r) label;
          inherit side id;
        };
    in
    prelude.unique (
      prelude.concatMap (
        c:
        prelude.concatMap (
          r:
          prelude.concatMap (
            e: undeclaredSide c r "from" e.from ++ undeclaredSide c r "to" e.to
          ) r.graph.edges
        ) (relationsOf c)
      ) cs
    );

  # EVERY ID THAT APPEARS AS AN EDGE ENDPOINT ANYWHERE IN THE LIST, indexed. The endpoint scan above
  # ranges over exactly this set, so subtracting it below is what makes the two shape scans a
  # PARTITION of the undeclared ids rather than two overlapping reports of the same one.
  #
  # ★ THIS SUBTRACTION IS LOAD-BEARING AND NOT A TIDINESS MEASURE. The substrate's `edge` puts BOTH
  # of its endpoints into the graph's VERTEX SET as well as into its edge list — measured — so a
  # vertex-set scan without it would re-report every undeclared endpoint a second time, under a
  # finding that says "isolated" about an id that is not.
  endpointIndex =
    cs:
    builtins.listToAttrs (
      prelude.concatMap (
        c:
        prelude.concatMap (
          r:
          prelude.concatMap (e: [
            {
              name = e.from;
              value = true;
            }
            {
              name = e.to;
              value = true;
            }
          ]) r.graph.edges
        ) (relationsOf c)
      ) cs
    );

  # THE UNDECLARED ISOLATED-VERTEX FACTS AS DATA — the third and last channel by which an id can
  # reach the assembly, closed on the same construction and against the same global index.
  #
  # ★ A GRAPH'S VERTEX SET IS A CHANNEL IN ITS OWN RIGHT. The substrate's node set absorbs a graph's
  # nodes whether or not any edge touches them, so a lone `vertex` overlaid into a contributed
  # graph invents a node exactly as an undeclared endpoint or an undeclared content key does. It was
  # measured doing so, on a green evaluation, which is why this is a refusal and not a note.
  #
  # ★ AND REFUSING IT DOES NOT MAKE A GRAPH'S VERTEX SET A SECOND DECLARATION — that is the reading
  # this deliberately does not take, and the distinction is the whole of why both can hold. To
  # DECLARE is to say a node is a member; the vertex set says only that an id was mentioned. Reading
  # a mention as a declaration would make the check agree with every edge it exists to refuse, since
  # the same union puts every mentioned endpoint into the vertex set. Reading it as a MENTION THAT
  # MUST BE BACKED BY A DECLARATION keeps `nodes` the sole declaring key and closes the channel.
  # The consequence is taken with eyes open: `parentGraph = scope.graph.node id` for an id no layer
  # declared is now a refusal, and the fix is to declare the id.
  undeclaredGraphVerticesOf =
    cs:
    let
      declared = declaredIndex cs;
      endpoints = endpointIndex cs;
    in
    prelude.unique (
      prelude.concatMap (
        c:
        prelude.concatMap (
          r:
          prelude.concatMap (
            id:
            prelude.optional (!(builtins.hasAttr id declared) && !(builtins.hasAttr id endpoints)) {
              contributor = c.name;
              inherit (r) label;
              inherit id;
            }
          ) r.graph.nodes
        ) (relationsOf c)
      ) cs
    );

  # THE CONTENT RECORDS, under the family name the diagnostic has to name them by. They are
  # enumerated rather than inlined for the reason `relationsOf` is: "the id is not declared" is not
  # actionable without the key a caller has to open to fix it, and a family read off a list is a
  # fact the finding carries rather than a string the message hard-codes twice.
  contentFamilies = [
    "decls"
    "kindById"
  ];

  # THE UNDECLARED-CONTENT-KEY FACTS AS DATA, on the construction the endpoint facts use and against
  # the same global index — rendered by the refusal rather than computed inside it.
  #
  # ★ THE UNION IS GLOBAL HERE TOO, AND FOR A REASON THIS HALF MAKES SHARPER. A layer supplying
  # content for a member another layer declared is not an edge case, it is the ordinary shape of a
  # layered assembly: a base enumerates the members and an override says something about them, which
  # is the case the ordered fold exists to settle. So a key is tested against what EVERY layer
  # declared, while the finding names the layer whose record carries it, because that is the text
  # that has to change.
  undeclaredContentKeysOf =
    cs:
    let
      declared = declaredIndex cs;
    in
    prelude.unique (
      prelude.concatMap (
        c:
        prelude.concatMap (
          family:
          prelude.concatMap (
            id:
            prelude.optional (!(builtins.hasAttr id declared)) {
              contributor = c.name;
              inherit family id;
            }
          ) (builtins.attrNames c.${family})
        ) contentFamilies
      ) cs
    );

  # Each contributed edge graph tagged with the contribution that offered it. The tag is the only
  # reason a name travels past the constructor, and it is what makes the refusal below actionable.
  labelledEdgeGraphs =
    cs: prelude.concatMap (c: map (g: g // { contributor = c.name; }) c.edgeGraphs) cs;

  # THE COLLISION FACTS AS DATA: every label claimed by more than one contribution, with the
  # contributions that claimed it. The refusal RENDERS this rather than computing it inline, so that
  # a diagnostic naming both contributors is a property something can read rather than one a reader
  # has to take on the message's word.
  collisionsOf =
    labelled:
    let
      byLabel = builtins.groupBy (g: g.label) labelled;
    in
    map (l: {
      label = l;
      contributors = map (g: g.contributor) byLabel.${l};
    }) (prelude.filter (l: builtins.length byLabel.${l} > 1) (builtins.attrNames byLabel));

  # The same facts read from a raw contribution list, for a caller that wants them ahead of the
  # refusal — the union itself composes the two halves above directly and normalises once.
  collisions =
    contributions: collisionsOf (labelledEdgeGraphs (prelude.imap0 normalise contributions));

  undeclaredEndpoints = contributions: undeclaredEndpointsOf (prelude.imap0 normalise contributions);

  undeclaredContentKeys =
    contributions: undeclaredContentKeysOf (prelude.imap0 normalise contributions);

  undeclaredGraphVertices =
    contributions: undeclaredGraphVerticesOf (prelude.imap0 normalise contributions);

  # `unionContributions { strategies ? { }; } contributions`: the defaulted
  # field is one closed options set, first, and the contributions — what is unioned — are the
  # subject, positional and last. `unionContributionsCore` is the unchecked core `assemble` calls.
  unionContributions = prelude.door {
    name = "gen-assemble.unionContributions";
    optional = [ "strategies" ];
  } (o: unionContributionsCore (o.strategies or { }));
  unionContributionsCore =
    strategies: contributions:
    let
      cs = prelude.imap0 normalise contributions;

      # ── THE LABEL REFUSALS, at the protocol boundary ──
      # A label names a DIMENSION, not a node. Two layers claiming one label is a genuine collision
      # with no order semantics to resolve it — unlike `decls`, where the ordered fold IS the
      # resolution — so it throws, and it names both contributors because "some layer" is not
      # actionable. The names it prints are the declared ones: the constructor above refuses a
      # contribution that has none, so there is no default for this refusal to degenerate into.
      labelled = labelledEdgeGraphs cs;

      offendingReserved = prelude.filter (r: prelude.any (g: g.label == r.label) labelled) reserved;

      colliding = collisionsOf labelled;

      checkedLabels =
        if offendingReserved != [ ] then
          throw "gen-assemble: a contribution offers the reserved label(s) ${
            builtins.toJSON (map (r: r.label) offendingReserved)
          }. ${
            prelude.concatMapStringsSep " " (
              r:
              "`${r.label}` is ${r.relation}, and a contribution offering it under that name would displace what another layer declared — contribute those edges as the named graph instead."
            ) offendingReserved
          }"
        else if colliding != [ ] then
          throw "gen-assemble: ${
            prelude.concatMapStringsSep "; " (
              c:
              "the label `${c.label}` is claimed by more than one contribution (${prelude.concatStringsSep ", " c.contributors})"
            ) colliding
          }. A label names a dimension rather than a node, so two claims on one label have no order semantics to settle them — merge the graphs into a single contribution, or give each its own label."
        else
          map (g: builtins.removeAttrs g [ "contributor" ]) labelled;

      # ── THE DECLARED-MEMBERSHIP REFUSAL, at the protocol boundary ──
      # An id a contribution names that is not in the declared member union is refused by name, over
      # all THREE channels by which an id can reach the assembly: an EDGE ENDPOINT, naming the
      # contributing layer, the edge label and the missing id; an ISOLATED GRAPH VERTEX, naming the
      # layer, the graph it arrived in and the missing id; and a `decls` or `kindById` KEY, naming the
      # layer, the family and the missing id. Between them they exhaust what the constructor reads
      # to build its node set, which is what turns "`nodes` is the only thing that says which
      # nodes exist" from an aspiration into a property of this boundary.
      #
      # ★ IT IS UNCONDITIONAL, AND IT IS UNCONDITIONAL BY CONSTRUCTION RATHER THAN BY DEFAULT. The
      # substrate's `strict` knob governs when the SUBSTRATE validates the containment relation;
      # this is the protocol's own boundary property, and a soundness refusal an evaluation-order
      # knob could switch off is the silence the refusal exists to close. `strict` never reaches
      # here — it is passed to the constructor, past this union — so there is no path by which it
      # could. The price is one eager pass over the merged edges, the same shape and cost as the
      # label check above.
      #
      # ★ AND THE GUARD BINDS THE WHOLE RESULT, not one key of it. Bound to `parentGraph` alone it
      # would be a property of which attribute a caller happens to read first, and a caller reading
      # only `decls` would receive a union built over edges naming nodes nobody declared.
      undeclared = undeclaredEndpointsOf cs;
      undeclaredVertices = undeclaredGraphVerticesOf cs;
      undeclaredContent = undeclaredContentKeysOf cs;

      # THE THREE CLASSES RENDER INTO ONE REFUSAL because they are one property with three
      # entrances. Each names an id no layer declared, each puts that id into the assembly by the
      # same union, and each is discharged by the same two moves. Splitting them into three throws
      # would make WHICH diagnostic a caller receives a fact about which entrance their contribution
      # used first. The two shape channels PARTITION rather than overlap — the vertex scan subtracts
      # every edge endpoint — so no id is reported twice under two descriptions of itself.
      findings =
        map (
          f:
          "the contribution `${f.contributor}` carries an edge under the label `${f.label}` whose `${f.side}` endpoint `${f.id}` is not a declared member"
        ) undeclared
        ++ map (
          f:
          "the contribution `${f.contributor}` carries an isolated vertex `${f.id}` in the graph under the label `${f.label}`, which is not a declared member"
        ) undeclaredVertices
        ++ map (
          f:
          "the contribution `${f.contributor}` carries a `${f.family}` entry for `${f.id}`, which is not a declared member"
        ) undeclaredContent;

      requireDeclaredMembership =
        result:
        if findings == [ ] then
          result
        else
          throw "gen-assemble: ${prelude.concatStringsSep "; " findings}. Membership is DECLARED: a contribution's `nodes` is the only thing that says which nodes exist, and every id a contribution names — an edge endpoint, a graph's isolated vertex, or a `decls`/`kindById` key — is checked against what every layer declared, because the node set absorbs them alike. So an id no layer declared is a node the contribution invents, admitted with nothing said. Declare the id in some contribution's `nodes` — any layer's will do, since one layer may relate, or say something about, what another declared — or drop the edge, vertex or entry that names it.";

      # SHAPE: commutative union. The result is a graph, and which layer went first is not
      # observable in the node set or the edge relations.
      shapeOf = f: scope.graph.overlays (map f cs);
    in
    requireDeclaredMembership {
      # The declared members ride with containment, because that is the relation whose graph carries
      # the assembly's membership: a declared id with no parent edge is a root, and a declared id
      # another layer contains is the same node reached by both declarations. They LEAD their own
      # contribution's containment shape — the enumeration is the caller's own declaration, and the
      # vertex sequence is content that rides the declared order.
      parentGraph = shapeOf (
        c:
        scope.graph.overlays [
          (declaredMembers c)
          c.parentGraph
        ]
      );
      importGraph = shapeOf (c: c.importGraph);
      edgeGraphs = checkedLabels;

      # CONTENT: the ordered fold, least-specific first, per the substrate's positional authority.
      # Two layers contributing for one node co-contribute; the fold settles them by position.
      decls = foldContent {
        field = "decls";
        inherit cs strategies;
      };
      kindById = foldContent {
        field = "kindById";
        inherit cs strategies;
      };
    };

  # The per-node ordered fold. `foldLayers` settles ONE record across ordered layers, so it is
  # applied per node id, over exactly the layers that named that id, in contribution order.
  #
  # ★ AN ID NO LAYER CONTRIBUTED A VALUE FOR IS ABSENT FROM THE RESULT, NOT PRESENT AND EMPTY. A
  # `null` entry means "this layer does not contribute", so an id whose every entry is `null` has no
  # layers — and folding the empty layer list answers `{ }`, which is a VALUE. That difference is
  # read downstream: the substrate's `kindById` filter keeps `{ }` and reads it as a declared kind,
  # telling the author they declared a kind named `{ }` when they declared none. The repair is here
  # and covers BOTH content families, because the defect is this fold's and not `kindById`': a special
  # case for `kindById` would leave `decls` minting the same present-empty out of an absence.
  #
  # It cannot lose a vertex, by construction rather than by survey: `decls` and `kindById` keys are a
  # vertex source, but an id known ONLY from a content key is already refused by the declared-
  # membership check, which ranges over the raw contributions before anything reaches this fold.
  foldContent =
    {
      field,
      cs,
      strategies,
    }:
    let
      layersFor = id: prelude.filter (l: l != null) (map (c: c.${field}.${id} or null) cs);
      ids = prelude.filter (id: layersFor id != [ ]) (
        builtins.attrNames (
          builtins.foldl' (acc: c: acc // builtins.mapAttrs (_: _: true) c.${field}) { } cs
        )
      );
    in
    prelude.genAttrs ids (
      id:
      let
        layers = layersFor id;
      in
      # Only kindById admits scalars. Recover the layer name on the refusal path.
      if prelude.any (l: !(builtins.isAttrs l)) layers then
        if field == "decls" then
          let
            bad = builtins.head (
              builtins.filter (c: (c.decls.${id} or null) != null && !(builtins.isAttrs c.decls.${id})) cs
            );
          in
          throw "gen-assemble: contribution `${bad.name}` requires a set for decls.${id}"
        else
          builtins.elemAt layers (builtins.length layers - 1)
      else
        algebra.record.foldLayers {
          inherit strategies layers;
        }
    );
in
{
  inherit
    unionContributionsCore
    unionContributions
    reserved
    normalise
    collisions
    undeclaredEndpoints
    undeclaredContentKeys
    undeclaredGraphVertices
    ;
}
