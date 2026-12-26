{ lib, ... }: with lib; let
  eval = schema: src: schema.transform (
    if isAttrs src then
      mapAttrs (name:
        if hasAttr name schema.item 
          then eval schema.item.${name}
        else if schema.items != null
          then eval schema.items
        else
          trivial.id
      ) src
    else if isList src then
      if schema.items != null then
        map (eval schema.items) src
      else
        src
    else
      builtins.throw "not implemented"
  );
in {
  schema.eval = eval;
}
