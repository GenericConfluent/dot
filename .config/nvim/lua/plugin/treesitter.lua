return {
    {
        "neovim-treesitter/nvim-treesitter",
        branch = "main",
        build = ":TSUpdate",
        lazy = false,
        dependencies = { "neovim-treesitter/treesitter-parser-registry" },
        config = function()
            -- WESL (extended WGSL) isn't in the parser registry; its grammar
            -- repo ships both the parser and queries, and handles plain WGSL.
            require("nvim-treesitter").setup({
                local_parsers = {
                    wesl = {
                        source = {
                            type = "self_contained",
                            url = "https://github.com/wgsl-tooling-wg/tree-sitter-wesl",
                            semver = false,
                            queries_path = "queries",
                        },
                        -- Pinned SHA: version discovery only runs for registry
                        -- parsers, not local_parsers; bump manually to update.
                        parser_manifest = {
                            parser_version = "3fa2b96bf5c217dae9bf663e2051fcdad0762c19",
                        },
                        filetypes = { "wesl", "wgsl" },
                    },
                },
            })
            vim.filetype.add({ extension = { wesl = "wesl" } })
            -- The plugin only registers filetypes for registry entries, not
            -- local_parsers, so map wgsl buffers to the wesl parser ourselves.
            vim.treesitter.language.register("wesl", { "wesl", "wgsl" })

            -- The registry names the parser janet_simple, but nvim detects
            -- .janet files as filetype "janet".
            vim.treesitter.language.register("janet_simple", "janet")

            require("nvim-treesitter").install({
                "c", "lua", "rust", "zig", "haskell", "python", "glsl", "kotlin", "wesl", "janet_simple",
                -- heex is injected into ~H sigils; eex covers .eex/.leex templates
                "elixir", "heex", "eex",
                -- svelte's highlights/injections inherit html and inject js/ts/css;
                -- html_tags/ecma/jsx are query-only bundles those grammars inherit from
                "svelte", "html", "html_tags", "javascript", "typescript", "ecma", "jsx", "css", "scss",
            })

            -- Highlighting is opt-in per buffer on the main branch; start it
            -- whenever a parser exists for the filetype.
            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    pcall(vim.treesitter.start, args.buf)
                end,
            })
        end,
    },
}
