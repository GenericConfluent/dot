-- Create an autocmd group
local lsp_group = vim.api.nvim_create_augroup('UserLspConfig', {})

vim.api.nvim_create_autocmd('LspAttach', {
    group = lsp_group,
    callback = function(ev)
        -- Enable completion triggered by <c-x><c-o>
        vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

        -- Leave hover to basedpyright so K doesn't show ruff's docs too.
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client.name == 'ruff' then
            client.server_capabilities.hoverProvider = false
        end

        -- Buffer local mappings.
        -- See `:help vim.lsp.*` for documentation on any of the below functions
        local opts = { buffer = ev.buf, remap = false }
        -- Gotos
        vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
        vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
        vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
        vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
        -- Info
        vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
        vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)
        vim.keymap.set('n', '<space>wl', function()
            print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
        end, opts)
        -- Do stuff for me.
        vim.keymap.set('n', '<leader>r', vim.lsp.buf.rename, opts)
        vim.keymap.set({ 'n', 'v' }, '<leader>a', vim.lsp.buf.code_action, opts)
        vim.keymap.set('n', '<leader>p', function()
            vim.lsp.buf.format { async = true }
        end, opts)
        -- Navigate issues.
        vim.keymap.set("n", "[d", vim.diagnostic.goto_prev)
        vim.keymap.set("n", "]d", vim.diagnostic.goto_next)
    end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
    group = lsp_group,
    callback = function(ev)
        vim.lsp.buf.format()
    end
})

vim.diagnostic.config({ virtual_text = true })

return {
    {
        'neovim/nvim-lspconfig',
        lazy = false,
        config = function()
            -- First, define/customize configs using vim.lsp.config() if needed
            -- Then enable them using vim.lsp.enable()
            
            -- Clangd with custom configuration
            -- Ubuntu only ships a versioned binary (clangd-18), so fall back to it.
            -- compile_commands.json is found automatically in <root>/build/.
            vim.lsp.config('clangd', {
                cmd = {
                    vim.fn.executable("clangd") == 1 and "clangd" or "clangd-18",
                    "--header-insertion=never",
                    "--fallback-style=llvm",
                    "--background-index",
                    -- Let clangd ask gcc for its system include paths.
                    "--query-driver=/usr/bin/c++,/usr/bin/g++*,/usr/bin/gcc*,/usr/bin/clang*",
                }
            })
            vim.lsp.enable('clangd')
            
            -- Python: basedpyright for types, ruff for lint/format.
            -- Both come from the project's .venv (via direnv).
            vim.lsp.enable('basedpyright')
            vim.lsp.enable('ruff')
            
            -- Lua LS with custom settings
            vim.lsp.config('lua_ls', {
                settings = {
                    Lua = {
                        diagnostics = {
                            globals = { "vim" }
                        }
                    }
                }
            })

            vim.lsp.enable('lua_ls')
            
            -- Rust Analyzer with default configuration
            vim.lsp.enable('rust_analyzer')
            
            -- TypeScript LS with default configuration
            vim.lsp.enable('ts_ls')
            
            -- Haskell LS with default configuration
            vim.lsp.enable('hls')
            
            -- Zig LS with default configuration
            vim.lsp.enable('zls')
            
            -- Kotlin Language Server with default configuration
            vim.lsp.enable('kotlin_language_server')

            -- Odin Language Server with defaults
            vim.lsp.enable('ols')

            -- ElixirLS must be built against the project's OTP, so it comes
            -- from the project's nix devShell (via direnv) rather than globally.
            vim.lsp.enable('elixirls')

            -- Typst: tinymist (successor to the deprecated typst-lsp).
            -- typstyle formatting so the format-on-save autocmd works.
            vim.lsp.config('tinymist', {
                settings = {
                    formatterMode = 'typstyle',
                    exportPdf = 'never',
                }
            })
            vim.lsp.enable('tinymist')
        end
    },
    {
        'hrsh7th/nvim-cmp',
        lazy = false,
        dependencies = {
            { 'hrsh7th/cmp-nvim-lsp' },
            { 'L3MON4D3/LuaSnip' },
            { 'saadparwaiz1/cmp_luasnip' },
        },
        config = function()
            local cmp = require("cmp")
            cmp.setup({
                snippet = {
                    expand = function(args)
                        require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
                    end
                },
                mapping = cmp.mapping.preset.insert({
                    ['<C-u>'] = cmp.mapping.scroll_docs(-4),
                    ['<C-d>'] = cmp.mapping.scroll_docs(4),
                    ['<C-Space>'] = cmp.mapping.complete(),
                    ['<C-e>'] = cmp.mapping.abort(),
                    ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
                }),
                sources = cmp.config.sources({
                    { name = "nvim_lsp" }
                })
            })
        end
    }
}
