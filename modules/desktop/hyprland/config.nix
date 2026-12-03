{ config, pkgs, lib, hyprland, ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;
    package = hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;

    # Hyprland 0.57 dropped the hyprlang (.conf) parser; its config is Lua only
    # now. Home Manager writes hyprland.lua from `extraConfig` below (settings is
    # left empty because HM's settings->Lua translation does not handle the old
    # hyprlang string syntax).
    configType = "lua";
    settings = { };

    extraConfig = ''
      -- Migrated from the previous hyprlang config to Hyprland's Lua API.
      -- API reference: https://wiki.hypr.land/Configuring/

      local mainMod = "SUPER"
      local scripts = os.getenv("HOME") .. "/Dotfiles/.config/hypr/scripts"

      -- NOTE: pywal border theming is a follow-up. The old config did
      --   source = ~/.cache/wal/colors-hyprland.conf  ($color11/$color14)
      -- which is hyprlang and cannot be `source`d from Lua. Static accents are
      -- used for now; see the chat for how to restore pywal colours via a Lua
      -- colours template that this config can `require`.
      local accent1 = "rgba(33ccffee)"
      local accent2 = "rgba(00ff99ee)"

      ------------------------------------------------------------------ monitors
      hl.monitor({ output = "eDP-1", mode = "1920x1200", position = "1920x2160", scale = 1 })
      hl.monitor({ output = "DP-1",  mode = "5120x2160", position = "0x0",       scale = 1 })
      hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1, mirror = "eDP-1" })

      ------------------------------------------------------------- env variables
      hl.env("XCURSOR_SIZE", "18")
      hl.env("XCURSOR_THEME", "Thono")
      -- Hardware-accelerate video in QtWebEngine (qutebrowser).
      hl.env("LIBVA_DRIVER_NAME", "iHD")
      hl.env("QTWEBENGINE_CHROMIUM_FLAGS", "--enable-features=VaapiVideoDecoder,VaapiVideoDecodeLinuxGL,CanvasOopRasterization --ignore-gpu-blocklist --enable-gpu-rasterization --enable-zero-copy")

      ------------------------------------------------------------- look and feel
      hl.config({
          general = {
              gaps_in = 5,
              gaps_out = 6,
              border_size = 3,
              col = {
                  active_border = { colors = { accent1, accent2 }, angle = 45 },
                  inactive_border = "rgba(59595900)",
              },
              layout = "dwindle",
          },
          decoration = {
              rounding = 10,
              active_opacity = 1.0,
              inactive_opacity = 1.0, -- was 1.8 in the old config (invalid; clamped)
              fullscreen_opacity = 1.0,
              shadow = { enabled = true, range = 5, render_power = 3, color = 0xee1a1a1a },
              blur = { enabled = false, size = 10, passes = 3, ignore_opacity = true, new_optimizations = true },
          },
          animations = { enabled = true },
          dwindle = { preserve_split = true },
          master = {
              orientation = "center",
              slave_count_for_center_master = 0,
              mfact = 0.5,
              always_keep_position = true,
          },
          misc = { disable_hyprland_logo = true, disable_splash_rendering = true },
          input = {
              kb_layout = "custom",
              kb_variant = "dvorak",
              follow_mouse = 1,
              sensitivity = 0,
              touchpad = { natural_scroll = true },
          },
          cursor = { no_hardware_cursors = true },
          xwayland = { force_zero_scaling = true },
      })

      ------------------------------------------------------------------ animations
      hl.curve("myBezier", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.0} } })
      hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "myBezier" })
      hl.animation({ leaf = "windowsOut",  enabled = true, speed = 7,  bezier = "myBezier", style = "popin 80%" })
      hl.animation({ leaf = "border",      enabled = true, speed = 10, bezier = "myBezier" })
      hl.animation({ leaf = "borderangle", enabled = true, speed = 8,  bezier = "myBezier" })
      hl.animation({ leaf = "fade",        enabled = true, speed = 7,  bezier = "myBezier" })
      hl.animation({ leaf = "workspaces",  enabled = true, speed = 6,  bezier = "myBezier" })

      --------------------------------------------------------------------- devices
      hl.device({ name = "ven_0488:00-0488:104a-touchpad", sensitivity = 0 })
      hl.device({ name = "elecom-trackball-mouse-huge-trackball-1", sensitivity = 0, scroll_method = "on_button_down", scroll_button = 279 })
      hl.device({ name = "kensington-eagle-trackball-mouse", sensitivity = 0, scroll_method = "on_button_down", scroll_button = 100, natural_scroll = true })

      ------------------------------------------------------------- workspace rules
      hl.workspace_rule({ workspace = "1", monitor = "eDP-1" })
      hl.workspace_rule({ workspace = "2", monitor = "eDP-1" })
      hl.workspace_rule({ workspace = "3", monitor = "eDP-1" })
      hl.workspace_rule({ workspace = "4", monitor = "eDP-1" })
      hl.workspace_rule({ workspace = "5", monitor = "eDP-1" })
      hl.workspace_rule({ workspace = "6",  monitor = "DP-1", layout = "master" })
      hl.workspace_rule({ workspace = "7",  monitor = "DP-1", layout = "master" })
      hl.workspace_rule({ workspace = "8",  monitor = "DP-1", layout = "master" })
      hl.workspace_rule({ workspace = "9",  monitor = "DP-1", layout = "master" })
      hl.workspace_rule({ workspace = "10", monitor = "DP-1", layout = "master" })

      --------------------------------------------------------------------- autostart
      hl.on("hyprland.start", function()
          hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")
          hl.exec_cmd(scripts .. "/initWallpaper")
          hl.exec_cmd(scripts .. "/initWaybar")
          hl.exec_cmd(scripts .. "/xdgdesktop")
          hl.exec_cmd(scripts .. "/gtkthemes")
          hl.exec_cmd("systemctl --user start hyprpolkitagent")
          hl.exec_cmd("libinput-gestures")
          hl.exec_cmd("conky")
      end)

      -- Lid switch (verify: switch binds in Lua may need adjustment)
      hl.bind("switch:Lid Switch", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/switch.sh"), { locked = true })

      ----------------------------------------------------------------------- binds
      hl.bind(mainMod .. " + RETURN",         hl.dsp.exec_cmd("kitty"))
      hl.bind(mainMod .. " + SHIFT + RETURN", hl.dsp.exec_cmd("kitty ranger"))
      hl.bind(mainMod .. " + S",              hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mainMod .. " + CTRL + SPACE",   hl.dsp.exec_cmd(".config/rofi/scripts/websearch"))
      hl.bind(mainMod .. " + SPACE",          hl.dsp.exec_cmd(".config/rofi/scripts/launcher"))
      hl.bind(mainMod .. " + F",              hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
      hl.bind(mainMod .. " + Q",              hl.dsp.window.close())
      hl.bind(mainMod .. " + T",              hl.dsp.exec_cmd("urxvt"))
      hl.bind(mainMod .. " + W",              hl.dsp.exec_cmd(".config/rofi/scripts/wallpaper"))
      hl.bind(mainMod .. " + SHIFT + W",      hl.dsp.exec_cmd(".config/waybar/scripts/wallpaper.sh"))
      hl.bind(mainMod .. " + X",              hl.dsp.exec_cmd(".config/rofi/scripts/powermenu"))
      hl.bind(mainMod .. " + SHIFT + X",      hl.dsp.exec_cmd(".config/hypr/scripts/lock"))
      hl.bind("CTRL + Q",                     hl.dsp.exec_cmd("qutebrowser"))
      hl.bind(mainMod .. " + E",              hl.dsp.exec_cmd("emacs"))

      hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
      hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
      hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
      hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

      -- Workspaces: SUPER+n focus, SUPER+SHIFT+n move, SUPER+CTRL+n move silently
      for i = 1, 10 do
          local key = i % 10 -- 10 maps to key 0
          hl.bind(mainMod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
          hl.bind(mainMod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
          hl.bind(mainMod .. " + CTRL + " .. key,    hl.dsp.window.move({ workspace = i, follow = false }))
      end

      hl.bind("Print",            hl.dsp.exec_cmd(scripts .. "/screenshot"))
      hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd(scripts .. "/screenshot --now"))

      hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(scripts .. "/brightness --inc"), { locked = true, repeating = true })
      hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(scripts .. "/brightness --dec"), { locked = true, repeating = true })
      hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(scripts .. "/volume --inc"),     { locked = true, repeating = true })
      hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(scripts .. "/volume --dec"),     { locked = true, repeating = true })

      hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
      hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

      ---------------------------------------------------------------- window rules
      -- Hyprland 0.57 honours maximize requests by default, which makes apps
      -- like kitty open maximized over everything. Ignore them globally (this
      -- is the rule the 0.57 example config ships).
      hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })

      hl.window_rule({ name = "code-ws2",      match = { class = "^(code)$" }, workspace = "2" })
      hl.window_rule({ name = "jxplorer-mon",  match = { class = "^com-ca-directory-jxplorer-JXplorer$" }, monitor = "0" })
      hl.window_rule({ name = "jxplorer-move", match = { class = "^com-ca-directory-jxplorer-JXplorer$" }, move = "100 100" })
      hl.window_rule({ name = "firefox-ws3",   match = { class = "^(firefox)$" }, workspace = "3" })
      hl.window_rule({ name = "firefox-op",    match = { class = "^(firefox)$" }, opacity = 1.0 })
      hl.window_rule({ name = "craft-ws4",     match = { class = "^(craft—afreshtakeondocuments-nativefier-e0958b)$" }, workspace = "4" })
      hl.window_rule({ name = "jxplorer-ws4",  match = { class = "^(jxplorer.sh)$" }, workspace = "4" })
      hl.window_rule({ name = "ranger-ws5",    match = { title = "^(ranger)$" }, workspace = "5" })
      hl.window_rule({ name = "discord-ws6",   match = { class = "^(discord)$" }, workspace = "6" })
      hl.window_rule({ name = "cider-ws7",     match = { class = "^(Cider)$" }, workspace = "7" })
      hl.window_rule({ name = "flameshot-mv",  match = { title = "^(flameshot)$" }, move = "0 0" })
      hl.window_rule({ name = "ads-op",        match = { class = "^(Apache Directory Studio)$", xwayland = true }, opacity = 1.0 })

      -- conky desktop widget: pinned to the bottom-left of DP-1 when connected
      hl.window_rule({
          name = "conky",
          match = { class = "^(conky)$" },
          float = true,
          monitor = "DP-1",
          move = "20 100%-380",
          pin = true,
          no_focus = true,
          no_blur = true,
          no_shadow = true,
          border_size = 0,
          rounding = 0,
      })
    '';
  };
}
