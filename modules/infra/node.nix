{ lib, flake-parts-lib, config, ... }: with lib; let
  # The layer of indirection
  module_node = types.submodule ({ ... }: {
    options.tf = mkOption {
      type = types.attrsOf (
        types.submodule config.nixus.module.node.tf
      );
    };

    options.nix = mkOption {
      type = types.attrsOf (
        types.submodule config.nixus.module.node.nix
      );
    };

    options.pb = mkOption {
      type = types.attrsOf (
        types.submodule config.nixus.module.node.pb
      );
    };

    # Use svc(service) node to declare order between group of nodes.
    options.svc = mkOption {
      type = types.attrsOf (
        types.submodule config.nixus.module.node.svc
      );
    };
  });

  module_common = { name, config, ... }: {
    options.requires = mkOption {
      type = types.listOf types.str;
      description = "List of required nodes.";
    };

    options.type = mkOption {
      type     = types.enum [ "Terraform" "NixOS" "Ansible" "Service" ];
      readOnly = true;
      description = "Type of the node.";
    };

    options.name = mkOption {
      type     = types.str;
      default  = name;
      readOnly = true;
      description = "Name of the node.";
    };

    options.id = mkOption {
      type     = types.str;
      readOnly = true;
      description = ''
        Identifier of the node.
        Automatically derived from type and name.
      '';
    };

    options.disabled = mkOption {
      type    = types.bool;
      default = false;
      description = "Whether this node is disabled.";
    };

    config = {
      id = config.type + "." + config.name;
    };
  };

in {

  options.perSystem = flake-parts-lib.mkPerSystemOption ( { ... } : {
    options.nixus.module.node.tf = mkOption {
      type     = types.deferredModule;
      internal = true;
    };

    options.nixus.module.node.nix = mkOption {
      type     = types.deferredModule;
      internal = true;
    };

    options.nixus.module.node.pb = mkOption {
      type     = types.deferredModule;
      internal = true;
    };

    options.nixus.module.node.svc = mkOption {
      type     = types.deferredModule;
      internal = true;
    };

    config.nixus.module.node.tf = ({ name, ... }: {
      imports = [ module_common ];

      options.backend = mkOption {
        type    = types.enum [ "terraform" "opentofu" ];
        default = "opentofu";
        description = ''
          Whether to use opentofu or terraform as the backend.
          Defaults to opentofu.
        '';
      };

      config = {
        type = "Terraform";
      };
    });

    config.nixus.module.node.nix = ({ ... }: {
      imports = [ module_common ];

      config = {
        type = "NixOS";
      };
    });

    config.nixus.module.node.pb = ({ ... }: {
      imports = [ module_common ];

      config = {
        type = "Ansible";
      };
    });

    config.nixus.module.node.svc = ({ ... }: {
      imports = [ module_common ];

      config = {
        type = "Service";
      };
    });

    options.nixus.node = mkOption {
      type = module_node;
    };

  });
}
