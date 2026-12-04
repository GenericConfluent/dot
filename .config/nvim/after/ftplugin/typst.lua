-- Prose settings for Typst; overrides the runtime ftplugin's list handling.

-- Hard-wrap (gq/gw) at a fixed column instead of the window width.
vim.opt_local.textwidth = 80

-- The runtime ftplugin adds 'n', whose list pattern treats any line starting
-- with digits (e.g. "1000 reads ...") as a numbered list and hang-indents the
-- rest of the paragraph. Plain paragraph formatting only.
vim.opt_local.formatoptions:remove("n")

-- Soft-wrap long lines at word boundaries rather than clipping them
-- (the global default is nowrap).
vim.opt_local.wrap = true
vim.opt_local.linebreak = true

vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. " | setl tw< fo< wrap< lbr<"
