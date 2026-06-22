{ lib, flake-parts-lib, config, nixus, ... }: with lib; let
  terranix = nixus.inputs.terranix;

  module_config = types.submodule ({ ... }: {
    freeformType = types.attrsOf types.anything;
  });
in {
  options.perSystem = flake-parts-lib.mkPerSystemOption ( { ... } : {
    options.terranix.config = mkOption {
      type = module_config;
    };

    options.terranix.package.config = mkOption {
      type = types.attrsOf types.package;

      description = ''
        Package of json config.
      '';

      readOnly = true;
    };
  });

  config.perSystem = { pkgs, config, ... }: let cfg = config.terranix;
    # Evaluates the terranix module and writes config.tf.json.
    mkConfig = name: value: terranix.lib.terranixConfiguration {
      inherit pkgs;
      modules = [
        value
      ];
    };
  in {
    terranix.package.config = mapAttrs mkConfig cfg.config;
  };

  config.flake.terranix = genAttrs config.systems (system: let
    cfg = config.allSystems.${system}.terranix;
  in {
    config = cfg.package.config;
  });
}
