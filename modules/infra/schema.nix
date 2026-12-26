{ lib, config, ... }: with lib; let
  cfg = config.nixus;
in {
  options.nixus.module.schema = mkOption {
    type     = types.deferredModule;
    internal = true;
  };

  config.nixus.module.schema = { ... }: {
    options.schema = mkOption {
      type = types.either (
        types.attrsOf (types.submodule cfg.module.schema)
      ) (
        types.submodule cfg.module.schema
      );

      default = {};
    };

    options.transform = mkOption {
      type = types.addCheck types.raw lib.isFunction;

      default = trivial.id;
    };
  };

  options.nixus.schema = mkOption {
    type = types.attrsOf (types.submodule cfg.module.schema);

    default  = {};
    internal = true;
  };
}
