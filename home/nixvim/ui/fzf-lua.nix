{
  programs.nixvim.keymaps = [
    {
      mode = "n";
      key = "<leader><space>";
      action.__raw = ''
        function()
          local cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
          -- The trailing slash tells pathshorten to abbreviate the last directory too.
          local prompt = vim.fn.pathshorten(cwd:gsub("/+$", "") .. "/", 1)
          require("fzf-lua").files({ cwd_prompt = false, prompt = prompt })
        end
      '';
      options.desc = "Find project file";
    }
  ];

  programs.nixvim.plugins.fzf-lua = {
    enable = true;
    keymaps = {
      "<leader>," = {
        action = "buffers";
        options = {
          desc = "Find buffer";
        };
      };
      "<leader>/" = {
        action = "live_grep";
        options = {
          desc = "Search project for text";
        };
      };
      "<leader>b/" = {
        action = "lgrep_curbuf";
        options = {
          desc = "Search buffer for text";
        };
      };
      "<leader>c/" = {
        action = "lsp_workspace_symbols";
        options = {
          desc = "Search workspace for symbol";
        };
      };
      "<leader>cR" = {
        action = "lsp_references";
        options = {
          desc = "Search workspace for symbol";
        };
      };
      "<leader>cD" = {
        action = "lsp_workspace_diagnostics";
        options = {
          desc = "Search workspace for diagnostic";
        };
      };
    };
  };
}
