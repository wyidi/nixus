{ lib, config, nixus-lib, ... }: with lib; let
  inherit (nixus-lib) schema toposort bfs;
in {
  config.nixus.schema.nodes = {
    transform = (v: concatLists (mapAttrsToList (_: mapAttrsToList (_: trivial.id)) v));

    item = let common = [ "id" "name" "requires" ]; in {
      tf = {
        items.transform = getAttrs (common ++ [ "backend" "parsed_input" "parsed_output" ]);
      };
      nix = { items.transform = getAttrs common; };
      pb  = { items.transform = getAttrs common; };
      svc = { items.transform = getAttrs common; };
    };
  };

  config.nixus.schema.graph = {
    transform = concatMapAttrs (_: mapAttrs' (_: v: nameValuePair v.id v.requires));
  };

  config.nixus.schema.services = {
    transform = (v: attrNames (getAttrs [ "svc" ] v));
  };

  config.flake = {
    nixus = genAttrs config.systems ( system: let
      nodes    = schema.eval config.nixus.schema.nodes    config.allSystems.${system}.nixus.node;
      graph    = schema.eval config.nixus.schema.graph    config.allSystems.${system}.nixus.node;
      services = schema.eval config.nixus.schema.services config.allSystems.${system}.nixus.node;
    in {
      plan = {
        inherit nodes;
        order = flatten (toposort graph); # topological ordering
      };

      plan_of = genAttrs services (name: let
        subgraph = bfs graph (concatStringsSep "." [ "Service" name ]);
      in {
        nodes = filter (node:
          hasAttr node.id subgraph
        ) nodes;
        order = flatten (toposort subgraph);
      });
    });
  };
}
