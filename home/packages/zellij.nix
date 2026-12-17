{ ... }:

{
  programs.zellij = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      theme = "catppuccin-macchiato";
      theme_dark = "catppuccin-macchiato";
      theme_light = "catppuccin-latte";

      # General behaviour
      default_layout = "default";
      default_mode = "normal";
      on_force_close = "detach";
      auto_layout = true;
      simplified_ui = false;
      mouse_mode = true;

      # Pane appearance
      pane_frames = true;
      pane_frame_style = "titles";
      ui.pane_frames = {
        rounded_corners = true;
        hide_session_name = false;
        border_style = "single";
      };

      scroll_buffer_size = 20000;
      scrollback_editor = "hx";

      copy_command = "wl-copy";
      copy_on_select = true;

      # Keep sessions recoverable without serializing the full pane viewport.
      session_serialization = true;
      serialization_interval = 60;

      # Keep startup clean; the settings screen remains available when needed.
      show_startup_tips = false;
      show_release_notes = false;
      show_setup_screen = false;
    };
  };
}
