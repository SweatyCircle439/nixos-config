{
    inputs,
    self,
    lib,
    ...
}:

let
    mkVim =
        pkgs: scheme:
        let
            vscodeLs = lib.getExe' pkgs.vscode-langservers-extracted;
        in
        (inputs.nvf.lib.neovimConfiguration {
            inherit pkgs;
            modules = [
                (
                    { lib, ... }:
                    {
                        vim = {
                            startPlugins = with pkgs.vimPlugins; [
                                vim-fugitive
                                vim-flog
                                undotree
                                otter-nvim
                            ];

                            globals = {
                                mapleader = " ";
                                flog_enable_extended_chars = 1;
                            };
                            lineNumberMode = "number";
                            syntaxHighlighting = true;
                            options = {
                                tabstop = 4;
                                shiftwidth = 4;
                                softtabstop = 4;
                                expandtab = true;
                                autoindent = true;
                                smartindent = true;
                                foldmethod = "indent";
                                foldlevelstart = 99;
                                synmaxcol = 0;
                                wildmenu = true;
                                hlsearch = true;
                                incsearch = true;
                                breakindent = true;
                                title = true;
                                termguicolors = true;
                                showmode = false;
                            };

                            clipboard = {
                                enable = true;
                                registers = "unnamedplus";
                                providers.wl-copy.enable = true;
                            };

                            theme =
                                if builtins.isAttrs scheme then
                                    {
                                        enable = true;
                                        name = "base16";
                                        base16-colors = {
                                            base00 = scheme.base00;
                                            base01 = scheme.base01;
                                            base02 = scheme.base02;
                                            base03 = scheme.base03;
                                            base04 = scheme.base04;
                                            base05 = scheme.base05;
                                            base06 = scheme.base06;
                                            base07 = scheme.base07;
                                            base08 = scheme.base08;
                                            base09 = scheme.base09;
                                            base0A = scheme.base0A;
                                            base0B = scheme.base0B;
                                            base0C = scheme.base0C;
                                            base0D = scheme.base0D;
                                            base0E = scheme.base0E;
                                            base0F = scheme.base0F;
                                        };
                                    }
                                else
                                    {
                                        enable = true;
                                        name = "catpuccin";
                                        style = "mocha";
                                    };
                            statusline.lualine = {
                                enable = true;
                                theme = "auto";
                            };

                            treesitter = {
                                enable = true;
                                highlight.enable = true;
                                indent.enable = true;
                                grammars = pkgs.vimPlugins.nvim-treesitter.allGrammars;
                            };

                            fzf-lua.enable = true;
                            git = {
                                enable = true;
                                gitsigns = {
                                    enable = true;
                                    codeActions.enable = false;
                                };
                            };

                            lsp = {
                                enable = true;
                                lspconfig.enable = true;
                                formatOnSave = false;

                                mappings = {
                                    goToDefinition = "gd";
                                    goToType = "gy";
                                    listImplementations = "gi";
                                    listReferences = "gr";
                                    renameSymbol = "gn";
                                    hover = "K";
                                };

                                servers = {
                                    nixd.settings.nixd = {
                                        formatting.command = [
                                            (lib.getExe pkgs.nixfmt)
                                            "--indent=4"
                                        ];
                                        nixpkgs.expr = "import (builtins.getFlake \"/home/sweatycircle439/nixos-config\").inputs.nixpkgs { }";
                                        options = {
                                            nixos.expr = "import (builtins.getFlake \"/home/sweatycircle439/nixos-config\").nixosConfigurations.nixinator.options";
                                            # nixinator.expr = "import (builtins.getFlake \"/home/sweatycircle439/nixos-config\").homeConfigurations.nixinator.options";
                                            # mcserver.expr = "import (builtins.getFlake \"/home/sweatycircle439/nixos-config\").nixosConfigurations.mcserver.options";
                                        };
                                    };

                                    tailwind = {
                                        enable = true;
                                        cmd = [
                                            (lib.getExe pkgs.tailwindcss-language-server)
                                            "--stdio"
                                        ];
                                        cmd_env.NODE_OPTIONS = "--require ${pkgs.writeText "oxide-stdout-guard.js" ''
                                            if (process.send) {
                                                console.log = console.error;
                                                console.info = console.error;
                                            }
                                        ''}";
                                        filetypes = [
                                            "css"
                                            "html"
                                            "javascript"
                                            "typescript"
                                            "svelte"
                                        ];
                                        root_markers = [
                                            "package.json"
                                            ".git"
                                            "vite.config.js"
                                            "vite.config.ts"
                                        ];
                                        settings.tailwindCSS.experimental.classRegex = [
                                            [
                                                ''/\*\s*tw\s*\*/\s*\[([\s\S]*?)\n\s*\]''
                                                ''["'`]([^"'`]*)["'`]?''
                                            ]
                                        ];
                                    };

                                    jsonls = {
                                        enable = true;
                                        cmd = [
                                            (vscodeLs "vscode-json-language-server")
                                            "--stdio"
                                        ];
                                        filetypes = [
                                            "json"
                                            "jsonc"
                                        ];
                                    };
                                    cssls = {
                                        enable = true;
                                        cmd = [
                                            (vscodeLs "vscode-css-language-server")
                                            "--stdio"
                                        ];
                                        filetypes = [
                                            "css"
                                            "scss"
                                            "less"
                                        ];
                                    };
                                    html = {
                                        enable = true;
                                        cmd = [
                                            (vscodeLs "vscode-html-language-server")
                                            "--stdio"
                                        ];
                                        filetypes = [ "html" ];
                                    };
                                    eslint = {
                                        enable = true;
                                        cmd = [
                                            (vscodeLs "vscode-eslint-language-server")
                                            "--stdio"
                                        ];
                                    };
                                };
                            };

                            languages = {
                                enableTreesitter = true;
                                nix = {
                                    enable = true;
                                    lsp.servers = [ "nixd" ];
                                    format.enable = false;
                                };
                                typescript = {
                                    enable = true;
                                    format.enable = false;
                                };
                                svelte = {
                                    enable = true;
                                    format.enable = false;
                                };
                                lua.enable = true;
                                clang.enable = true;
                            };

                            diagnostics = {
                                enable = true;
                                config.virtual_text = {
                                    prefix = "E>";
                                    current_line = true;
                                };
                            };

                            autocomplete.blink-cmp = {
                                enable = true;
                                setupOpts.keymap."<Tab>" = [
                                    (lib.generators.mkLuaInline ''
                                        function(cmp)
                                            if cmp.is_visible() then return cmp.select_and_accept() end
                                        end
                                    '')
                                    "fallback"
                                ];
                            };

                            keymaps = [
                                {
                                    mode = "n";
                                    key = "<leader>r";
                                    action = "<cmd>FzfLua live_grep<cr>";
                                    desc = "Ripgrep";
                                }
                                {
                                    mode = "n";
                                    key = "<leader>e";
                                    action = "<cmd>FzfLua files<cr>";
                                    desc = "Files";
                                }
                                {
                                    mode = "n";
                                    key = "<leader>b";
                                    action = "<cmd>FzfLua buffers<cr>";
                                    desc = "Buffers";
                                }
                                {
                                    mode = "n";
                                    key = "<leader>u";
                                    action = "<cmd>UndotreeToggle<cr>";
                                    desc = "Undotree";
                                }
                                {
                                    mode = "n";
                                    key = "<leader>q";
                                    action = "<cmd>Gitsigns setqflist<cr>";
                                    desc = "Hunks to quickfix";
                                }
                                {
                                    mode = "n";
                                    key = "<leader>s";
                                    action = "<cmd>Gitsigns stage_hunk<cr>";
                                    desc = "Stage hunk";
                                }
                                {
                                    mode = "n";
                                    key = "<leader>g";
                                    action = "<cmd>vert Flogsplit<cr>";
                                    desc = "Flog";
                                }
                                {
                                    mode = "i";
                                    key = "<S-Tab>";
                                    action = "<Nop>";
                                    silent = true;
                                }
                                {
                                    mode = "n";
                                    key = "<leader>f";
                                    lua = true;
                                    silent = true;
                                    action = "function() vim.lsp.buf.format({ async = true }) end";
                                    desc = "Format buffer";
                                }
                                {
                                    mode = "x";
                                    key = "<leader>f";
                                    lua = true;
                                    silent = true;
                                    action = ''
                                        function()
                                            vim.lsp.buf.format({
                                                async = true,
                                                range = {
                                                    start = vim.api.nvim_buf_get_mark(0, "<"),
                                                    ["end"] = vim.api.nvim_buf_get_mark(0, ">"),
                                                },
                                            })
                                        end
                                    '';
                                    desc = "Format selection";
                                }
                            ];

                            augroups = [
                                {
                                    name = "IndentProperly";
                                    clear = true;
                                }
                            ];
                            autocmds = [
                                {
                                    group = "IndentProperly";
                                    event = [ "FileType" ];
                                    pattern = [ "*" ];
                                    callback = lib.generators.mkLuaInline ''
                                        function() vim.cmd("setlocal tabstop=4 shiftwidth=4 softtabstop=4 expandtab") end
                                    '';
                                }
                                {
                                    event = [ "FileType" ];
                                    pattern = [
                                        "markdown"
                                        "nix"
                                    ];
                                    callback = lib.generators.mkLuaInline ''
                                        function()
                                            vim.schedule(function()
                                                pcall(require("otter").activate,
                                                    { "json", "css", "html", "typescript", "javascript", "lua", "cpp" },
                                                    true, true, nil)
                                            end)
                                        end
                                    '';
                                }
                            ];

                            luaConfigRC.gpr = lib.nvim.dag.entryAnywhere ''
                                vim.api.nvim_create_user_command("GPR", function(opts)
                                    local owner, repo, pr = unpack(opts.fargs)
                                    local jq = [[.[] | "\(.path):\(.line // .original_line):\(.user.login): \(.body | gsub("\n";" "))"]]
                                    local out = vim.fn.system({
                                        "gh", "api",
                                        ("repos/%s/%s/pulls/%s/comments"):format(owner, repo, pr),
                                        "--paginate", "--jq", jq,
                                    })
                                    vim.fn.setqflist({}, " ", { lines = vim.split(out, "\n", { trimempty = true }) })
                                    vim.cmd.copen()
                                end, { nargs = "+" })
                            '';
                        };
                    }
                )
            ];
        }).neovim;
in
{
    flake.lib.mkVim = mkVim;
    perSystem =
        {
            system,
            pkgs,
            ...
        }:
        {
            packages.vim = inputs.wrappers.lib.wrapPackage {
                inherit pkgs;
                binName = "vim";
                runtimeInputs = with pkgs; [
                    nodejs
                    fzf
                    ripgrep
                    self.packages.${system}.git
                    bat
                    coreutils
                    gh
                    luajit
                    clang-tools
                    wl-clipboard
                ];
                package = mkVim pkgs false;
            };
        };
}
