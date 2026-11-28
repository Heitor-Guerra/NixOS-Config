{ pkgs, ... }:

let
  vars = import ../profile-vars.nix { inherit pkgs; };
  languages = vars.languages;

  languageServers = builtins.listToAttrs (
    builtins.map (language: {
      name = language.lsp;
      value = {
        binary = {
          arguments = language.arguments or [ ];
        };

        settings = language.settings or { };
      };
    }) (builtins.filter (language: language ? lsp) (builtins.attrValues languages))
  );
in
{
  programs.zed-editor = {
    enable = true;

    extensions = [
      "catppuccin"
    ];

    userSettings = {
      tab_bar.show = true;

      title_bar = {
        show_menus = false;
        show_onboarding_banner = false;
        show_project_items = true;
        show_branch_name = true;
      };

      status_bar = {
        active_language_button = false;
        cursor_position_button = false;
      };

      search.button = false;
      tab_size = 4;
      autosave = "on_window_change";
      auto_signature_help = true;
      auto_update = false;
      format_on_save = "on";
      ui_font_weight = 300.0;
      buffer_font_weight = 300.0;
      buffer_font_family = "JetBrainsMono Nerd Font";
      restore_on_startup = "last_session";
      when_closing_with_no_tabs = "close_window";

      lsp = languageServers;

      project_panel = {
        hide_hidden = true;
        hide_root = false;
        git_status = false;
        hide_gitignore = false;
        button = true;
        file_icons = true;
      };

      base_keymap = "Zed";
      buffer_font_size = 13.0;

      telemetry = {
        diagnostics = false;
        metrics = false;
        anthropic_retention = false;
      };

      theme = {
        mode = "dark";
        light = "Catppuccin Latte";
        dark = "Catppuccin Mocha";
      };
    };

    userKeymaps = [
      {
        context = "Workspace";
        bindings."ctrl-s" = "workspace::Save";
      }
      {
        context = "Workspace";
        bindings."shift-s" = "workspace::SaveAs";
      }
      {
        context = "Workspace";
        bindings."alt-s" = "workspace::SaveAll";
      }
      {
        context = "((Editor && jupyter) && !ContextEditor)";
        bindings."shift-enter" = "repl::Run";
      }
      {
        bindings."ctrl-/" = "editor::ToggleComments";
      }
      {
        context = "Workspace";
        bindings."ctrl-shift-f" = "pane::DeploySearch";
      }
      {
        bindings."ctrl-f" = "buffer_search::Deploy";
      }
      {
        context = "Terminal";
        bindings."ctrl-shift-f" = null;
      }
      {
        bindings."alt-down" = "editor::AddSelectionBelow";
      }
      {
        bindings."alt-up" = "editor::AddSelectionAbove";
      }
      {
        bindings."alt-j" = "editor::SelectPrevious";
      }
      {
        bindings."alt-k" = "editor::SelectNext";
      }
      {
        bindings."alt-l" = "editor::SelectAllMatches";
      }
      {
        bindings.f2 = "task::Spawn";
      }
    ];
  };
}
