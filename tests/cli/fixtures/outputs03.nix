inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } ({ inputs, ... } :{
  flake = { };

  systems = [ "aarch64-darwin" "x86_64-darwin" "x86_64-linux" ];

  imports = [
    inputs.nixus.flakeModule
  ];

  perSystem = { ... }: {
    nixus.node.tf."A" = {
      output = {
        X = {
          address     = "\${local.X}";
          type        = "string";
          placeholder = "MOCKED_VALUE";
          sensitive   = false;
        };
      };
    };
    
    terranix.config."A" = {
      locals = {
        X = "REAL_VALUE";
      };
    };

    nixus.node.tf."B" = {
      requires = [ "Terraform.A" ];

      input = { X = "A.X"; };
    };

    terranix.config."B" = {
      resource.terraform_data.Y = {
        input = {
          X = "\${var.X}";
        };
      };
    };
  };
})
