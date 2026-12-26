{ lib, config, nixus-lib, ... }: with lib; let
  inherit (nixus-lib) toposort bfs;
in {
  config.nixus.schema.nodes = {
    transform = (v: concatLists (mapAttrsToList (_: mapAttrsToList (_: trivial.id)) v));

    schema = let common = [ "id" "name" "requires" ]; in {
      tf = {
        transform = getAttrs (common ++ [ "backend" "parsed_input" "parsed_output" ]);
      };
      nix = { transform = getAttrs common; };
      pb  = { transform = getAttrs common; };
      svc = { transform = getAttrs common; };
    };
  };

  config.nixus.schema.graph = {
    transform = concatMapAttrs (_: mapAttrs' (_: v: nameValuePair v.id v.requires));
  };

  config.flake = {
    nixus = genAttrs config.systems ( system: let

      nodes = builtins.concatLists (mapAttrsToList (_: v:
        mapAttrsToList (_: trivial.id) v
      ) config.allSystems.${system}.nixus.node);

      graph = concatMapAttrs (_: value: mapAttrs' (_: value: 
        nameValuePair value.id value.requires
      ) value) config.allSystems.${system}.nixus.node;

      services = attrNames (config.allSystems.${system}.nixus.node.svc);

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
