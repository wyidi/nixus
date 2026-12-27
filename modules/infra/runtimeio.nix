{ lib, ... }: with lib; {
  config.nixus.module.node.tf = ({ config, ... }: {
    # ----What module user sees----
    options.input = mkOption {
      type = types.attrsOf types.str;
    };

    options.output = mkOption {
      type = types.attrsOf (types.submodule ({ name, ... }: {
        options.path = mkOption {
          type = types.str;
        };

        options.type = mkOption {
          type = types.str;
        };

        options.placeholder = mkOption {
          type = types.anything;
        };

        options.sensitive = mkOption {
          type    = types.bool;
          default = true;
        };
      }));
    };
    # -----------------------------

    # ----What rust cli sees----
    options.parsed_input = mkOption {
      type = types.listOf (types.submodule ({ ... }: {
        options.name = mkOption {
          type = types.str;
        };

        options.node_id = mkOption {
          type = types.str;
        };

        options.output_name = mkOption {
          type = types.str;
        };
      }));
      readOnly = true;
      internal = true;
    };

    options.parsed_output = mkOption {
      type = types.listOf (types.submodule ({ ... }: {
        options.name = mkOption {
          type = types.str;
        };

        options.path = mkOption {
          type = types.str;
        };
      }));
      readOnly = true;
      internal = true;
    };
    # --------------------------

    config.parsed_input = mapAttrsToList (name: value:
      builtins.throw "TODO"
    ) config.input;

    config.parsed_output = mapAttrsToList (name: value:
      builtins.throw "TODO"
    ) config.output;
  });

  config.perSystem = { config, ... }: {
    config.terranix.config = mapAttrs (_: node: let
      variable = mapAttrs (_: str: let
        strs = splitString "." str;

        target = elemAt strs 1;
        name   = elemAt strs 2;

        attrPath = throwIfNot (length strs == 2) "path should only have two levels" [ target "output" name ];

        output = attrByPath attrPath null config.nixus.node.tf;
      in {
        type      = output.type;
        default   = output.placeholder;
        sensitive = output.sensitive;
      }) node.input;
    in {

      inherit variable;

    }) config.nixus.node.tf;

    # TODO: declare implicit dependency caused by runtime io
  };
}

