{ lib, ... }: with lib; {
  config.nixus.module.node.tf = ({ ... }: {
    options.input = mkOption {
      type = type.attrsOf types.str;
    };

    options.output = mkOption {
      type = type.attrsOf (types.submodule ({ name, ... }: {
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

