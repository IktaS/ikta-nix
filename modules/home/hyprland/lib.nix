{
  lib,
  pkgs,
}: let
  inherit
    (lib)
    concatStringsSep
    drop
    elemAt
    filter
    foldl'
    hasPrefix
    length
    map
    removePrefix
    splitString
    trim
    ;

  toLua = lib.generators.toLua {};
  mkInline = lib.generators.mkLuaInline;

  # A hyprlang key/value is either a number, a boolean or a string.
  parseScalar = v:
    if v == "true"
    then true
    else if v == "false"
    then false
    else if builtins.match "[0-9]+" v != null
    then builtins.fromJSON v
    else v;

  # "transform,3" -> { transform = 3; }
  pairsToAttrs = xs:
    if length xs < 2
    then {}
    else
      {
        ${elemAt xs 0} = parseScalar (elemAt xs 1);
      }
      // pairsToAttrs (drop 2 xs);

  direction = d:
    {
      l = "left";
      r = "right";
      u = "up";
      d = "down";
    }
    .${
      d
    } or d;

  # Bare single-digit keys are keysyms ("1".."0"), not keycodes. Only the
  # multi-digit numeric keys in the vi-swap binds (43/44/45/46) are keycodes.
  keyToLua = key:
    if builtins.match "[0-9]+" key != null && builtins.stringLength key > 1
    then "code:${key}"
    else key;

  modsToLua = mods: let
    expanded =
      map
      (m:
        if m == "$modifier"
        then "SUPER"
        else if m == "CONTROL"
        then "CTRL"
        else m)
      (filter (m: m != "") (splitString " " (trim mods)));
  in
    concatStringsSep " + " expanded;

  mkKeyString = mods: key: let
    m = modsToLua mods;
    k = keyToLua (trim key);
  in
    if m == ""
    then k
    else "${m} + ${k}";

  numOrString = v:
    if builtins.match "[0-9]+" v != null
    then v
    else toLua v;

  dispatcherLua = disp: args: let
    name = trim disp;
    arg = trim (concatStringsSep "," (map trim args));
  in
    {
      exec = "hl.dsp.exec_cmd(${toLua arg})";
      killactive = "hl.dsp.window.close()";
      pseudo = "hl.dsp.window.pseudo()";
      layoutmsg = "hl.dsp.layout(${toLua arg})";
      fullscreen = "hl.dsp.window.fullscreen()";
      togglefloating = ''hl.dsp.window.float({ action = "toggle" })'';
      movewindow = "hl.dsp.window.move({ direction = ${toLua (direction arg)} })";
      swapwindow = "hl.dsp.window.swap({ direction = ${toLua (direction arg)} })";
      movefocus = "hl.dsp.focus({ direction = ${toLua (direction arg)} })";
      workspace = "hl.dsp.focus({ workspace = ${numOrString arg} })";
      movetoworkspace = "hl.dsp.window.move({ workspace = ${numOrString arg} })";
      togglespecialworkspace = "hl.dsp.workspace.toggle_special()";
      cyclenext = "hl.dsp.window.cycle_next()";
      bringactivetotop = "hl.dsp.window.bring_to_top()";
      exit = "hl.dsp.exit()";
      submap = "hl.dsp.submap(${toLua arg})";
      pin = "hl.dsp.window.pin()";
    }
    .${
      name
    } or (throw "hyprland: unknown dispatcher '${name}'");

  # "$modifier SHIFT,D, Vesktop, exec, vesktop"
  mkBind = line: let
    fields = map trim (splitString "," line);
    mods = elemAt fields 0;
    key = elemAt fields 1;
    description = elemAt fields 2;
    dispatcher = elemAt fields 3;
    args = drop 4 fields;
  in {
    _args = [
      (mkKeyString mods key)
      (mkInline (dispatcherLua dispatcher args))
      {inherit description;}
    ];
  };

  # "$modifier, mouse:272, movewindow"
  mkBindm = line: let
    fields = map trim (splitString "," line);
    mods = elemAt fields 0;
    key = elemAt fields 1;
    dispatcher = elemAt fields 2;
    expr =
      if dispatcher == "movewindow"
      then "hl.dsp.window.drag()"
      else if dispatcher == "resizewindow"
      then "hl.dsp.window.resize()"
      else throw "hyprland: unknown mouse dispatcher '${dispatcher}'";
  in {
    _args = [
      (mkKeyString mods key)
      (mkInline expr)
      {mouse = true;}
    ];
  };

  # "NIXOS_OZONE_WL, 1" or "QT_QPA_PLATFORM=wayland;xcb"
  mkEnv = line: let
    s = trim line;
    byComma = splitString "," s;
    byEquals = splitString "=" s;
  in
    if length byComma > 1
    then {
      _args = [
        (trim (elemAt byComma 0))
        (trim (concatStringsSep "," (drop 1 byComma)))
      ];
    }
    else {
      _args = [
        (trim (elemAt byEquals 0))
        (trim (concatStringsSep "=" (drop 1 byEquals)))
      ];
    };

  # "monitor=DP-1,1920x1080@143.98,0x180,1.0,transform,3"
  mkMonitor = line: let
    s = trim line;
    fields = map trim (splitString "," (removePrefix "monitor=" s));
    base = {
      output = elemAt fields 0;
      mode = elemAt fields 1;
      position = elemAt fields 2;
      scale = elemAt fields 3;
    };
    extra = pairsToAttrs (drop 4 fields);
  in
    base // extra;

  # "workspace=1,monitor:DP-1,default:true"
  mkWorkspace = line: let
    s = trim line;
    fields = map trim (splitString "," (removePrefix "workspace=" s));
    workspace = elemAt fields 0;
    rest = drop 1 fields;
    attrs =
      foldl' (
        acc: field: let
          kv = splitString ":" field;
        in
          acc
          // {
            ${elemAt kv 0} = parseScalar (concatStringsSep ":" (drop 1 kv));
          }
      ) {}
      rest;
  in
    {inherit workspace;} // attrs;

  # "[workspace 1 silent] qpwgraph"
  mkExec = entry: let
    m = builtins.match "[[]([^]]*)[]] (.*)" entry;
    ruleStr =
      if m == null
      then null
      else elemAt m 0;
    cmd =
      if m == null
      then entry
      else elemAt m 1;
    ws =
      if ruleStr == null
      then null
      else builtins.match "workspace ([0-9]+) silent" ruleStr;
    rule =
      if ws == null
      then null
      else {workspace = "${elemAt ws 0} silent";};
  in {inherit cmd rule;};
in {
  inherit
    mkBind
    mkBindm
    mkEnv
    mkExec
    mkMonitor
    mkWorkspace
    parseScalar
    toLua
    ;
}
