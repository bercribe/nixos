{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.local.vim;
in {
  options.local.vim = with lib;
  with types; {
    languageServers = mkOption {
      type = attrsOf (nullOr package);
      description = "Language servers to use. Key is the name of the LSP in nvim-lspconfig, value is the package.";
      default = {};
    };
    treesitterParsers = mkOption {
      type = listOf str;
      description = "Treesitter parsers to use";
      default = [];
    };
    devdocsLanguages = mkOption {
      type = listOf str;
      description = "DevDocs languages to install - list available through :DevDocs install";
      default = [];
    };
    filetypes = mkOption {
      type = attrsOf (submodule {
        options = {
          tabsize = mkOption {
            type = int;
            description = "Sets tabstop and shiftwidth options";
            default = 4;
          };
          expandtab = mkOption {
            type = bool;
            description = "Sets expandtab option";
            default = true;
          };
          commentPattern = mkOption {
            type = str;
            description = "Populates comment bind";
            default = "";
          };
        };
      });
      description = "FileType autocmds. Keyed on pattern to use, usually the file extension. Check using :set filetype";
      default = {};
    };
  };

  config = {
    local.vim = {
      languageServers = with pkgs; {
        astro = astro-language-server;
        bashls = bash-language-server;
        clangd = clang-tools; # c lsp
        gdscript = null;
        gleam = gleam;
        glsl_analyzer = glsl_analyzer; # shader lsp
        glslls = lib.mkIf (lib.meta.availableOn pkgs.stdenv.hostPlatform glslls) glslls; # shader lsp
        jsonls = vscode-langservers-extracted;
        just = just-lsp;
        lua_ls = lua-language-server;
        nixd = nixd;
        pyright = pyright;
        ruff = ruff; # python linter
        rust_analyzer = rust-analyzer;
        sqls = sqls;
        tinymist = tinymist; # typst lsp
        ts_ls = typescript-language-server;
        yamlls = yaml-language-server;
      };
      # https://github.com/tree-sitter/tree-sitter/wiki/List-of-parsers
      treesitterParsers = [
        "astro"
        "bash"
        "cpp"
        "css"
        "gdscript"
        "gleam"
        "glsl"
        "html"
        "javascript"
        "json"
        "just"
        "lua"
        "nix"
        "python"
        "rust"
        "sql"
        "typescript"
        "typst"
        "yaml"
      ];
      # :DevDocs install
      devdocsLanguages = [
        "astro"
        "bash"
        "cpp"
        "css"
        "godot~4.7"
        "html"
        "javascript"
        "lua~5.1"
        "nix"
        "python~3.14"
        "rust"
        "typescript"
      ];
      # check with :set filetype
      filetypes = {
        "*" = {};
        astro.commentPattern = "//";
        cpp.commentPattern = "//";
        gdscript.commentPattern = "#";
        gleam.commentPattern = "//";
        gleam.tabsize = 2;
        glsl.commentPattern = "//";
        json.tabsize = 2;
        lua.commentPattern = "--";
        nix.commentPattern = "#";
        nix.tabsize = 2;
        python.commentPattern = "#";
        rust.commentPattern = "//";
        sh.commentPattern = "#";
        typst.commentPattern = "//";
        yaml.tabsize = 2;
      };
    };

    programs.neovim = {
      enable = true;
      defaultEditor = true;
      withRuby = false;
      withPython3 = false;
      plugins = with pkgs.vimPlugins; [
        blink-cmp-git # completion source for issues/PRs/commits/mentions
        fzf-lua # quick opener w/ fzf
        nvim-dap # debugger
        nvim-dap-view # debugger UI
        nvim-lspconfig # language servers
        nvim-web-devicons # icons, used by fzf-lua's file/git pickers
        pkgs.errata.vimPlugins.pr-review # github PR review
        typst-preview-nvim # live preview for typst
        yazi-nvim # file picker
        {
          plugin = blink-cmp; # auto completion
          type = "lua";
          config = ''
            require('blink.cmp').setup({
              -- C-y to accept
              -- C-space: Open menu or open docs if already open
              -- C-n/C-p or Up/Down: Select next/previous item
              -- C-e: Hide menu
              -- C-k: Toggle signature help (if signature.enabled = true)
              keymap = {
                preset = 'default',
                -- swap space and y
                ['<C-space>'] = { 'select_and_accept', 'fallback' },
                ['<C-y>'] = { 'show', 'show_documentation', 'hide_documentation' },
              },

              appearance = {
                nerd_font_variant = 'mono'
              },
              completion = { documentation = { auto_show = false } },
              sources = {
                default = { 'lsp', 'path', 'snippets', 'buffer' },
                per_filetype = {
                  prreview = { 'git', inherit_defaults = true },
                  gitcommit = { 'git', inherit_defaults = true },
                  markdown = { 'git', inherit_defaults = true },
                },
                providers = {
                  git = {
                    module = 'blink-cmp-git',
                    name = 'Git',
                  },
                },
              },
              fuzzy = { implementation = "prefer_rust_with_warning" }
            })
          '';
        }
        {
          plugin = devdocs-nvim; # devdocs.io lookup
          type = "lua";
          config = ''
            require('devdocs').setup({
              ensure_installed = {${lib.concatMapStringsSep ", " (l: "'${l}'") cfg.devdocsLanguages}},
            })
          '';
        }
        {
          plugin = gitsigns-nvim; # buffer + git integration
          type = "lua";
          config = "require('gitsigns').setup({
              numhl = true;
              word_diff = true;
            })";
        }
        {
          plugin = nvim-origami; # folding
          type = "lua";
          config = ''
            require("origami").setup({})
          '';
        }
        {
          plugin = nvim-treesitter; # syntax highlighting
          type = "lua";
          config = ''
            require('nvim-treesitter.configs').setup({
              highlight = {enable = true},
              incremental_selection = {
                enable = true,
                keymaps = {
                  node_incremental = "v",
                  node_decremental = "V",
                },
              },
            })
          '';
        }
        {
          plugin = oil-nvim; # file explorer
          type = "lua";
          config = "require('oil').setup()";
        }
        (nvim-treesitter.withPlugins (p: map (t: p."${t}") cfg.treesitterParsers))
      ];
      initLua = let
        lspServers = with lib; concatStringsSep ", " (mapAttrsToList (name: _: "'${name}'") cfg.languageServers);

        filetypeAutocmds = with lib;
          concatStrings (mapAttrsToList (pattern: {
              tabsize,
              expandtab,
              ...
            }: ''
              vim.api.nvim_create_autocmd('FileType', {
                pattern = {'${pattern}'},
                callback = function()
                  vim.opt.tabstop = ${toString tabsize}
                  vim.opt.shiftwidth = ${toString tabsize}
                  vim.opt.expandtab = ${
                if expandtab
                then "true"
                else "false"
              }
                end,
              })
            '')
            cfg.filetypes);

        commentCommands = with lib; ''
          local comment_patterns = {
          ${
            concatStringsSep "\n" ((mapAttrsToList (pattern: {commentPattern, ...}: ''${pattern} = "${commentPattern} <CR>",'')) (filterAttrs (_: {commentPattern, ...}: ((stringLength commentPattern) > 0)) cfg.filetypes))
          }
          }

          vim.keymap.set({"n", "v"}, "<leader>cl", function()
            local comment_pattern = comment_patterns[vim.bo.filetype] or ""
            local keys = vim.api.nvim_replace_termcodes(":norm 0i" .. comment_pattern, true, false, true)
            vim.api.nvim_feedkeys(keys, "n", false)
          end)
          vim.keymap.set({"n", "v"}, "<leader>cr", function()
            local comment_pattern = comment_patterns[vim.bo.filetype] or ""
            local keys = vim.api.nvim_replace_termcodes(":norm I" .. comment_pattern, true, false, true)
            vim.api.nvim_feedkeys(keys, "n", false)
          end)
        '';

        astroTsFixup = ''
          vim.lsp.config['astro'] = {
            init_options = {
              typescript = {
                tsdk = "${pkgs.typescript}/lib/node_modules/typescript/lib",
              },
            },
          }
        '';
      in ''
        ${builtins.readFile ./vim.lua}

        -- comment commands
        ${commentCommands}

        -- lsp servers
        ${astroTsFixup}
        vim.lsp.enable({
          ${lspServers}
        })

        -- filetype autocmds
        ${filetypeAutocmds}
      '';
      extraPackages = let
        lsp = with lib; filter (s: s != null) (mapAttrsToList (_: pkg: pkg) cfg.languageServers);
        fmt = with pkgs; [alejandra];
        devdocsDeps = with pkgs; [jq curl pandoc];
      in
        lsp ++ fmt ++ devdocsDeps;
    };
  };
}
