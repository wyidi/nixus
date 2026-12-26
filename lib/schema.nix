{ lib, ... }: with lib; let
  eval = schema: src: schema.transform (
    if isAttrs src then
      mapAttrs (name: if hasAttr name schema.schema then eval schema.${name} else trivial.id) src
    else if isList src then
      map (eval schema.schema) src
    else
      builtins.throw "not implemented"
  );
in {
  schema.eval = eval;
}
