{ lib, ... }: with lib; {
  config.nixus.module.node.tf = ({ config, ... }: {
    # ----What module user sees----
    options.input = mkOption {
      type = types.attrsOf types.str;
    };

    options.output = mkOption {
      type = types.attrsOf (types.submodule ({ name, ... }: {
        options.address = mkOption {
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

        options.node_type = mkOption {
          type = types.str;
          default = "Terraform";
        };

        options.node_name = mkOption {
          type = types.str;
        };

        options.output_name = mkOption {
          type = types.str;
        };
      }));
      readOnly = true;
      internal = true;
    };
    # --------------------------

    config.parsed_input = mapAttrsToList (input_name: str: let strs = splitString "." str;
      node_name   = elemAt strs 0;
      output_name = elemAt strs 1;
    in {
      name = input_name;
      inherit node_name;
      inherit output_name;
    }) config.input;

  });

  config.perSystem = { config, ... }: {
    config.terranix.config = mapAttrs (_: node: let
      variable = listToAttrs (map (v: let
        attrPath = [ 
          v.node_name "output" v.output_name
        ];
        output = throwIfNot (v.node_type == "Terraform") "only output from terraform node is supported" (
          attrByPath attrPath null config.nixus.node.tf
        );
      in {
        name = v.name;

        value = {
          type      = output.type;
          default   = output.placeholder;
          sensitive = output.sensitive;
        };
      }) node.parsed_input);

      output = mapAttrs (_: v: {
        value     = v.address;
        sensitive = v.sensitive;
      }) node.output;
    in {
      inherit variable;
      inherit output;
    }) config.nixus.node.tf;

    # TODO: declare implicit dependency caused by runtime io
  };
}

