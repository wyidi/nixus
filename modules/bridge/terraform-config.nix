{ lib, flake-parts-lib, config, nixus, ... }: with lib; let
  terranix = nixus.inputs.terranix;

  module_config = types.submodule ({ ... }: {
    freeformType = types.attrsOf types.anything;
  });

  module_backend = types.submodule ({ ... }: {
    options.type = mkOption {
      type = types.enum [ "local" "s3" ];
      default = "local";
    };

    options.bucket = mkOption {
      type = types.str;
    };

    options.keyPrefix = mkOption {
      type = types.str;
      default = "terraform";
    };

    options.region = mkOption {
      type = types.str;
    };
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

    options.terranix.backend = mkOption {
      type = module_backend;
    };

  });

  config.perSystem = { pkgs, config, ... }: let cfg = config.terranix;
    backendModule = name: optionalAttrs (cfg.backend.type == "s3") {
      backend."s3" = {
        bucket = cfg.backend.bucket;
        key    = "${cfg.backend.keyPrefix}/${name}/terraform.tfstate";
        region = cfg.backend.region;
      };
    };

    # Evaluates the terranix modules in-process and writes config.tf.json.
    mkConfig = name: value: terranix.lib.terranixConfiguration {
      inherit pkgs;
      modules = [
        value
        (backendModule name)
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
