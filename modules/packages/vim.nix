{ inputs, self, ... }:

{
    perSystem =
        { system, lib, ... }:
        let
            pkgs = import inputs.nixpkgs {
                inherit system;
                config.allowUnfree = true;
            };
        in
        {
            packages.vim = inputs.wrappers.lib.wrapPackage {
                inherit pkgs;
                runtimeInputs = with pkgs; [
                    nodejs
                    fzf
                    ripgrep
                    self.packages.${system}.git
                    bat
                    coreutils
                    gh
                    luajit
                ];
                package = pkgs.vim-full.customize {
                    vimrcConfig = {
                        packages.vimPlugins = with pkgs.vimPlugins; {
                            start = [
                                vim-sensible
                                vim-fugitive
                                vim-commentary
                                coc-nvim
                                vim-javascript
                                yats-vim
                                copilot-vim
                                vim-css-color
                                vim-airline
                                vim-one
                                vim-SyntaxRange
                                fzf-vim
                                gitgutter
                                vim-flog
                                indentLine
                                undotree
                                (pkgs.vimUtils.buildVimPlugin {
                                    pname = "vim-svelte-plugin";
                                    version = "unstable";
                                    src = pkgs.fetchFromGitHub {
                                        owner = "leafOfTree";
                                        repo = "vim-svelte-plugin";
                                        rev = "b698830180e3ea27a44a747238e0f1291b5a38d7";
                                        sha256 = "klUtok9i4suWAaQa2lE+ufrw9UPo8+I7fkMc9a7uv2g=";
                                    };
                                })
                            ];
                        };
                        customRC = ''
                            let g:coc_global_extensions = ['coc-json', 'coc-css', 'coc-html', 'coc-tsserver', 'coc-svelte', 'coc-git', 'coc-eslint', 'coc-lua']
                            let g:coc_config_home = "${
                                pkgs.linkFarm "coc" {
                                    "coc-settings.json" = pkgs.writeTextFile {
                                        name = "coc-settings.json";
                                        text = builtins.toJSON {
                                            # languageserver.nil = {
                                            #     command = "nil";
                                            #     filetypes = [ "nix" ];
                                            #     rootPatterns = [
                                            #         "flake.nix"
                                            #         ".git"
                                            #     ];
                                            #     settings.nil = {
                                            #         formatting.command = [
                                            #             "nixfmt"
                                            #             "--indent=4"
                                            #         ];
                                            #         nix.flake.autoArchive = true;
                                            #     };
                                            # };
                                            languageserver = {
                                                nixd = {
                                                    command = lib.getExe pkgs.nixd;
                                                    filetypes = [ "nix" ];
                                                    rootPatterns = [
                                                        "flake.nix"
                                                        ".git"
                                                    ];
                                                    settings.nixd = {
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
                                                };
                                                tailwind = {
                                                    command = lib.getExe pkgs.tailwindcss-language-server;
                                                    env.NODE_OPTIONS = "--require ${pkgs.writeText "oxide-stdout-guard.js" ''
                                                        if (process.send) {
                                                            console.log = console.error;
                                                            console.info = console.error;
                                                        }
                                                    ''}";
                                                    args = [ "--stdio" ];
                                                    filetypes = [
                                                        "css"
                                                        "html"
                                                        "javascript"
                                                        "typescript"
                                                        "svelte"
                                                    ];
                                                    rootPatterns = [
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
                                            };
                                            "diagnostic.virtualText" = true;
                                            "diagnostic.virtualTextCurrentLineOnly" = false;
                                            "diagnostic.virtualTextPrefix" = "E>";
                                        };
                                    };
                                }
                            }"
                            let g:mapleader = " "
                            syntax on

                            set number
                            " set relativenumber
                            filetype plugin indent on

                            highlight CocFloating guifg=#cdd6f4 guibg=#1e1e2e
                            highlight CocFloatBorder guifg=#585b70 guibg=#1e1e2e
                            highlight CocMenuSel guifg=#cdd6f4 guibg=#45475a
                            "source ~/.vim/theme.vim
                            colorscheme catppuccin
                            silent! AirlineTheme one
                            let g:fzf_colors =
                                \ { 'fg':      ['fg', 'Normal'],
                                \   'bg':      ['bg', 'Normal'],
                                \   'hl':      ['fg', 'Comment'],
                                \   'fg+':     ['fg', 'CursorLine', 'CursorColumn', 'Normal'],
                                \   'bg+':     ['bg', 'CursorLine', 'CursorColumn'],
                                \   'hl+':     ['fg', 'Statement'],
                                \   'info':    ['fg', 'PreProc'],
                                \   'border':  ['fg', 'Ignore'],
                                \   'prompt':  ['fg', 'Conditional'],
                                \   'pointer': ['fg', 'Exception'],
                                \   'marker':  ['fg', 'Keyword'],
                                \   'spinner': ['fg', 'Label'],
                                \   'header':  ['fg', 'Comment'] }
                            augroup CocDiagnosticHighlights
                                autocmd!
                                autocmd ColorScheme,User CocNvimInit highlight CocErrorHighlight gui=underline guisp=#ff0000
                                autocmd ColorScheme,User CocNvimInit highlight CocWarningHighlight gui=underline guisp=#eeaa00
                                autocmd ColorScheme,User CocNvimInit highlight CocInfoHighlight gui=underline guisp=#0000ff
                                autocmd ColorScheme,User CocNvimInit highlight CocHintHighlight gui=underline guisp=#ffff00
                            augroup END

                            let g:vim_svelte_plugin_use_typescript = 1
                            let g:vim_svelte_plugin_load_full_syntax = 1

                            set synmaxcol=0
                            set wildmenu
                            set hlsearch
                            set incsearch
                            set breakindent
                            set title
                            set termguicolors
                            set noshowmode

                            let g:markdown_fenced_languages = ['bash=sh', 'css', 'html', 'js=javascript', 'ts=typescript', 'python']
                            packadd! editorconfig
                            let g:javascript_plugin_jsdoc = 1

                            function! s:show_documentation()
                                if index(['vim','help'], &filetype) >= 0
                                    execute 'h '.expand('<cword>')
                                else
                                    call CocActionAsync('doHover')
                                endif
                            endfunction

                            noremap <silent> K :call <SID>show_documentation()<CR>
                            nmap <silent> gd <Plug>(coc-definition)
                            nmap <silent> gy <Plug>(coc-type-definition)
                            nmap <silent> gi <Plug>(coc-implementation)
                            nmap <silent> gr <Plug>(coc-references)
                            nmap <silent> gn <Plug>(coc-rename)
                            imap <silent> <S-Tab> <Nop>
                            inoremap <silent><expr> <Tab>
                                \ coc#pum#has_item_selected() ? coc#_select_confirm() :
                                \ exists('b:_copilot.suggestions') ? copilot#Accept("\<CR>") : ""
                            nnoremap <leader>r :Rg<cr>
                            nnoremap <leader>e :Files<cr>
                            nnoremap <leader>b :Buffers<cr>
                            nmap <leader>u :UndotreeToggle<cr>
                            nmap <leader>q :GitGutterQuickFix<cr>
                            nmap <leader>s :GitGutterStageHunk<cr>
                            nmap <leader>g :vert Flogsplit<cr>
                            nmap <silent> <leader>f <Plug>(coc-format)
                            xmap <silent> <leader>f <Plug>(coc-format-selected)

                            let g:copilot_no_tab_map = v:true

                            command! -nargs=+ GPR call GPR(<f-args>)

                            function! GPR(owner, repo, pr) abort
                                let l:jq = '.[] | "\(.path):\(.line // .original_line):\(.user.login): \(.body | gsub("\n";" "))"'
                                let l:cmd = 'gh api repos/' . a:owner . '/' . a:repo . '/pulls/' . a:pr . '/comments --paginate --jq ' . shellescape(l:jq)
                                cgetexpr system(l:cmd)
                                copen
                            endfunction

                            let g:flog_enable_extended_chars=1

                            set tabstop=4
                            set shiftwidth=4
                            set expandtab
                            augroup IdentMyFuckingFilesProperly
                                autocmd!
                                autocmd FileType * setlocal tabstop=4 shiftwidth=4 softtabstop=4 expandtab
                            augroup END
                            set autoindent
                            set smartindent
                            " let g:indent_guides_enable_on_vim_startup = 1
                            " let g:indent_guides_guide_size = 1
                            let g:indentLine_char = '┇'
                            let g:indentLine_color_gui = '#303446'

                            set clipboard=unnamedplus
                        '';
                    };
                };
            };
        };
}
