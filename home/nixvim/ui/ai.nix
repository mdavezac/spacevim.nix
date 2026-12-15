{
  pkgs,
  nixvimPkgs ? null,
  herdrNvim,
  herdrNvimNav,
  ...
}: let
  vimPlugins = if nixvimPkgs != null then nixvimPkgs.vimPlugins else pkgs.vimPlugins;
  flattenPlugin = vimPlugins.flatten-nvim;
  plenaryPlugin = vimPlugins.plenary-nvim;
  herdrNvimPlugin = pkgs.vimUtils.buildVimPlugin {
    pname = "herdr-nvim";
    version = "1.1.0";
    src = herdrNvim;
  };
  herdrNvimNavPlugin = pkgs.vimUtils.buildVimPlugin {
    pname = "herdr-nvim-nav";
    version = "unstable";
    src = herdrNvimNav;
  };
  herdrNvimWithDirenv = pkgs.writeShellScript "herdr-nvim-with-direnv" ''
    # herdr starts the sidebar daemon directly, bypassing an interactive shell.
    # Only enable direnv when the agent's Git workspace explicitly has an .envrc.
    repo_root="$(${pkgs.git}/bin/git rev-parse --show-toplevel 2>/dev/null || true)"
    # Use a deterministic project socket so link handlers can find this instance.
    socket_args=()
    if [ -n "$repo_root" ]; then
      socket_dir="$HOME/.local/state/nvim/herdr"
      mkdir -p "$socket_dir"
      socket="$socket_dir/$(${pkgs.coreutils}/bin/printf '%s' "$repo_root" | ${pkgs.coreutils}/bin/sha256sum | ${pkgs.coreutils}/bin/cut -c1-16).sock"
      if [ ! -S "$socket" ]; then
        socket_args=(--listen "$socket")
      fi
    fi
    # Use the profile's Nixvim wrapper, not pkgs.neovim: the latter lacks the
    # packaged plugin runtime required by the generated init.lua.
    if [ -n "$repo_root" ] && [ -f "$repo_root/.envrc" ]; then
      exec ${pkgs.direnv}/bin/direnv exec "$repo_root" nvim "''${socket_args[@]}" "$@"
    fi
    exec nvim "''${socket_args[@]}" "$@"
  '';
in {
  programs.nixvim = {
    extraPlugins = [
      plenaryPlugin
      flattenPlugin
      herdrNvimPlugin
      herdrNvimNavPlugin
    ];
    keymaps = [
      {
        key = "<C-h>";
        mode = "t";
        action = "<C-\\><C-n><C-h>";
        options = {
          remap = true;
          silent = true;
          desc = "Navigate left";
        };
      }
      {
        key = "<C-j>";
        mode = "t";
        action = "<C-\\><C-n><C-j>";
        options = {
          remap = true;
          silent = true;
          desc = "Navigate down";
        };
      }
      {
        key = "<C-k>";
        mode = "t";
        action = "<C-\\><C-n><C-k>";
        options = {
          remap = true;
          silent = true;
          desc = "Navigate up";
        };
      }
      {
        key = "<C-l>";
        mode = "t";
        action = "<C-\\><C-n><C-l>";
        options = {
          remap = true;
          silent = true;
          desc = "Navigate right";
        };
      }
      {
        key = "<leader>ac";
        mode = "x";
        action.__raw = ''require("herdr-nvim").comment_selection'';
        options.desc = "Comment selection";
      }
      {
        key = "<leader>ac";
        mode = "n";
        action.__raw = ''require("herdr-nvim").comment_line'';
        options.desc = "Comment line";
      }
      {
        key = "<leader>al";
        mode = "n";
        action.__raw = ''require("herdr-nvim").list_comments'';
        options.desc = "List comments";
      }
      {
        key = "<leader>as";
        mode = "n";
        action.__raw = ''function() require("herdr-nvim").send_all({ submit = false }) end'';
        options.desc = "Paste comments to agent";
      }
      {
        key = "<leader>aS";
        mode = "n";
        action.__raw = ''function() require("herdr-nvim").send_all({ submit = true }) end'';
        options.desc = "Send comments to agent";
      }
      {
        key = "<leader>ai";
        mode = "x";
        action.__raw = ''require("herdr-nvim").ref_selection'';
        options.desc = "Reference selection at agent cursor";
      }
      {
        key = "<leader>ai";
        mode = "n";
        action.__raw = ''require("herdr-nvim").ref_line'';
        options.desc = "Reference line at agent cursor";
      }
      {
        key = "<leader>ad";
        mode = "n";
        action.__raw = ''function() _G.herdr_nvim_send_diagnostic() end'';
        options.desc = "Send diagnostic to Herdr agent";
      }
    ];
    extraConfigLua = ''
      require("herdr-nvim-nav").setup()

      -- Define herdr mappings explicitly: its default guarded mappings warn
      -- when this generated configuration is sourced again.
      local herdr = require("herdr-nvim")
      herdr.setup({ keymaps = false })

      _G.herdr_nvim_send_diagnostic = function()
        local bufnr = vim.api.nvim_get_current_buf()
        local diagnostic = vim.diagnostic.get(bufnr, { lnum = vim.api.nvim_win_get_cursor(0)[1] - 1 })[1]
        if not diagnostic then
          vim.notify("No diagnostic at the cursor", vim.log.levels.INFO)
          return
        end

        local file = vim.api.nvim_buf_get_name(bufnr)
        if file == "" then
          vim.notify("herdr-nvim: buffer has no file to reference", vim.log.levels.WARN)
          return
        end

        local agents = require("herdr-nvim.agents")
        local dispatch = require("herdr-nvim.dispatch")
        local prompt = require("herdr-nvim.prompt")
        local ui = require("herdr-nvim.ui")
        local agent_list, err = agents.list()
        if not agent_list then
          vim.notify("herdr-nvim: " .. err, vim.log.levels.ERROR)
          return
        end

        local function send(agent)
          local severity = vim.diagnostic.severity[diagnostic.severity] or "DIAGNOSTIC"
          local source = diagnostic.source and (" (" .. diagnostic.source .. ")") or ""
          local location = prompt.format_ref({
            file = file,
            start_line = diagnostic.lnum + 1,
            end_line = (diagnostic.end_lnum or diagnostic.lnum) + 1,
          }, { cwd = agent.cwd })
          local payload = string.format("Please fix this diagnostic at %s%s%s: %s", location, severity, source, diagnostic.message)
          local ok, send_err = dispatch.send(agent.pane_id, payload, { submit = true })
          if not ok then
            vim.notify("herdr-nvim: " .. send_err, vim.log.levels.ERROR)
            return
          end
          vim.notify("herdr-nvim: sent diagnostic to " .. agent.title)
        end

        local agent = agents.resolve(agent_list)
        if agent then
          send(agent)
        else
          ui.pick_agent(agent_list, send)
        end
      end

      require("flatten").setup({
        hooks = {
          -- Keep the nested editor alive until the host-side buffer is closed.
          -- This lets pi observe the completed edit before the guest exits.
          should_block = function(_)
            return true
          end,
        },
        window = {
          open = function(ctx)
            local target = ctx.stdin_buf or ctx.files[1]
            if not target then
              return
            end

            if vim.g.flatten_external_editor_float == false then
              local win = vim.fn.win_getid(vim.fn.winnr("#"))
              vim.api.nvim_win_set_buf(win, target.bufnr)
              return target.bufnr, win
            end

            local width = math.floor(vim.o.columns * 0.9)
            local height = math.floor(vim.o.lines * 0.8)
            local win = vim.api.nvim_open_win(target.bufnr, true, {
              relative = "editor",
              row = math.floor((vim.o.lines - height) * 0.5),
              col = math.floor((vim.o.columns - width) * 0.5),
              width = width,
              height = height,
              border = "rounded",
              style = "minimal",
              title = " Editor ",
              title_pos = "center",
            })

            vim.wo[win].relativenumber = true
            vim.wo[win].number = true
            vim.api.nvim_set_current_win(win)
            vim.cmd("startinsert")

            local function close_editor()
              if vim.bo[target.bufnr].modified then
                local name = vim.api.nvim_buf_get_name(target.bufnr)
                if name == "" then
                  vim.notify("External editor buffer has no file name", vim.log.levels.ERROR)
                  return
                end
                local parent = vim.fn.fnamemodify(name, ":h")
                if parent ~= "." then
                  vim.fn.mkdir(parent, "p")
                end
                vim.cmd("write")
              end
              if vim.api.nvim_buf_is_valid(target.bufnr) then
                vim.api.nvim_buf_delete(target.bufnr, { force = true })
              end
            end

            local function discard_editor()
              if vim.api.nvim_buf_is_valid(target.bufnr) then
                vim.api.nvim_buf_delete(target.bufnr, { force = true })
              end
            end

            vim.keymap.set("n", "q", close_editor, { buffer = target.bufnr, noremap = true, silent = true, desc = "Save and close external editor" })
            vim.keymap.set("n", "Q", discard_editor, { buffer = target.bufnr, noremap = true, silent = true, desc = "Discard and close external editor" })

            return target.bufnr, win
          end,
          focus = "first",
        },
      })

      -- Toggle where flattened external editors open:
      -- floating window by default, or the alternate Sidekick/terminal window.
      vim.g.flatten_external_editor_float = true
      vim.keymap.set("n", "<leader>ae", function()
        vim.g.flatten_external_editor_float = not vim.g.flatten_external_editor_float
        vim.notify("External editor: " .. (vim.g.flatten_external_editor_float and "floating" or "alternate window"))
      end, { desc = "Toggle external editor window" })
    '';
    plugins = {
      # CodeCompanion uses plenary and registers its completion provider with
      # blink.cmp for CodeCompanion chat/input buffers.
      codecompanion = {
        enable = false;
        settings = {
          adapters.acp.codex.__raw = ''
            function()
              return require("codecompanion.adapters").extend("codex", {
                defaults = {
                  auth_method = "chat-gpt";
                  session_config_options = {
                    model = "gpt-5.6-luna";
                    thought_level = "medium";
                  };
                },
                env = {},
              })
            end
          '';
          interactions.chat.adapter = "codex";
          interactions.cli = {
            agent = "codex";
            agents.codex = {
              cmd = "codex";
              args = [];
              description = "OpenAI Codex CLI";
              provider = "terminal";
            };
          };
          display.action_palette.provider = "snacks";
        };
      };
    };
  };
  programs.nixvim.extraPackages = [pkgs.codex pkgs.codex-acp];

  # herdr-nvim reads this independently of Nixvim.  Its daemon is started in
  # the target agent pane's cwd, so `direnv exec .` loads that project's .envrc.
  home.file.".config/herdr-nvim/config.toml".text = ''
    [sidebar]
    nvim_bin = "${herdrNvimWithDirenv}"
  '';
}
