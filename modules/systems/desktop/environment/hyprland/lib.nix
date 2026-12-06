# Helpers for writing Hyprland's Lua config via home-manager `settings`.
{lib}: let
  toLua = lib.generators.toLua {};
in {
  # hl.dsp.<name>(<table or string>)
  dsp = name: args: lib.generators.mkLuaInline "hl.dsp.${name}(${lib.optionalString (args != null) (toLua args)})";
  exec = cmd: lib.generators.mkLuaInline "hl.dsp.exec_cmd(${toLua cmd})";

  bindWith = flags: keys: action: {_args = [keys action] ++ lib.optional (flags != {}) flags;};
  bind = keys: action: {_args = [keys action];};

  # hl.on("hyprland.start", ...) entry
  onStartWith = rules: cmd: {
    _args = [
      "hyprland.start"
      (lib.generators.mkLuaInline "function() hl.exec_cmd(${toLua cmd}${lib.optionalString (rules != {}) ", ${toLua rules}"}) end")
    ];
  };
  onStart = cmd: {
    _args = [
      "hyprland.start"
      (lib.generators.mkLuaInline "function() hl.exec_cmd(${toLua cmd}) end")
    ];
  };
}
