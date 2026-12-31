-- core UI 2
require('vim._core.ui2').enable({
    enable = true,
    msg = {
        targets = 'cmd',
        cmd = { height = 0.5, },
        dialog = { height = 0.5, },
        msg = { height = 0.5, timeout = 4500 },
        pager = { height = 0.5, },
    },
})

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.expandtab = true
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.termguicolors = true; -- this doesn't reliably get set in tmux sessions over ssh
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.undofile = true
vim.o.scrolloff = 8
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.inccommand = "split"
vim.o.updatetime = 250
vim.o.confirm = true
vim.o.cursorline = true

-- binds
-- switch to alt file
vim.keymap.set({ "n", "v" }, "<leader>a", ":e #<CR>")
vim.keymap.set({ "n", "v" }, "<leader>A", ":sf #<CR>")
-- change working dir
local original_cwd = vim.fn.getcwd()
vim.keymap.set({ "n", "v" }, "<leader>cd", ":cd %:h<CR>")
vim.keymap.set({ "n", "v" }, "<leader>cb", ":cd -<CR>")
vim.keymap.set({ "n", "v" }, "<leader>co", function() vim.cmd.cd(original_cwd) end)
-- comments
vim.keymap.set({ "n", "v" }, "<leader>cu", ":norm ^diwx<CR>")
-- black hole delete
vim.keymap.set("v", "<leader>d", '"_d')
vim.keymap.set("n", "<leader>dd", '"_dd')
-- sorting
vim.keymap.set("n", "<leader>oa", "vi{:sort<CR>")
vim.keymap.set("n", "<leader>ol", "vi[:sort<CR>")
vim.keymap.set("v", "<leader>o", ":sort<CR>")
-- paste
vim.keymap.set({ "n", "v" }, "<leader>p", '"+p')
-- quickfix
vim.keymap.set({ "n", "v" }, "<leader>qo", function()
    local qf_open = false
    for _, win in ipairs(vim.fn.getwininfo()) do
        if win.quickfix == 1 then
            qf_open = true
            break
        end
    end
    if qf_open then
        vim.cmd("cclose")
    else
        vim.cmd("copen")
    end
end)
vim.keymap.set({ "n", "v" }, "<leader>qc", function() vim.fn.setqflist({}, 'r') end)
vim.keymap.set({ "n", "v" }, "<leader>ql", function()
    vim.fn.setqflist({ {
        bufnr = vim.fn.bufnr('%'),
        lnum = vim.fn.line('.'),
        text = vim.api.nvim_get_current_line(),
    } }, 'a')
end)
vim.keymap.set({ "n", "v" }, "<leader>qd", function() vim.diagnostic.setqflist() end)
vim.keymap.set({ "n", "v" }, "<leader>qy", function()
    local lines = {}
    for _, item in ipairs(vim.fn.getqflist()) do
        local fname = vim.fn.bufname(item.bufnr)
        table.insert(lines, fname .. ':' .. item.lnum)
    end
    vim.fn.setreg('"', table.concat(lines, '\n'))
end)
vim.keymap.set({ "n", "v" }, "<leader>qr",
    [[:cdo s/\V | update<Left><Left><Left><Left><Left><Left><Left><Left><Left>]])
-- replace
vim.keymap.set("n", "<leader>R", [[:%s/\V]])
vim.keymap.set("v", "<leader>R", [[:s/\V]])
-- tabs
vim.keymap.set("n", "<leader>tn", ":tab split<CR>")
-- shell
vim.keymap.set("n", "<leader>ts", ":te zsh<CR>i")
-- write
vim.keymap.set({ "n", "v" }, "<leader>w", ":noa w<CR>")
-- copy
vim.keymap.set("v", "<leader>y", '"+y')
vim.keymap.set("n", "<leader>yy", '"+yy')
vim.keymap.set("n", "<leader>yp", [[:let @+ = expand('%')<CR>]])
vim.keymap.set("n", "<leader>yr", [[:let @+ = system('realpath ' . shellescape(expand('%')))<CR>]])
vim.keymap.set("n", "<leader>yl", [[:let @+ = expand('%') . ':' . line('.')<CR>]])
vim.keymap.set("n", "<leader>yg",
    [[:let @+ = system('gtgh --upstream origin --path "' . expand('%') . '" --line ' . line('.'))<CR>]])
vim.keymap.set("n", "<leader>yG", [[:let @+ = system('gtgh --path "' . expand('%') . '" --line ' . line('.'))<CR>]])
-- swap command key
vim.keymap.set({ "n", "v" }, ":", ";")
vim.keymap.set({ "n", "v" }, ";", ":")
-- indent pasted lines
vim.keymap.set("n", "<leader>[", "'[V']<")
vim.keymap.set("n", "<leader>]", "'[V']>")

-- fzf-lua
vim.keymap.set({ "n", "v" }, "<leader>f", ":FzfLua files<CR>")
vim.keymap.set("n", "<leader>g", ":FzfLua live_grep<CR>")
vim.keymap.set("v", "<leader>g", ":FzfLua grep_visual<CR>")
vim.keymap.set({ "n", "v" }, "<leader>b", ":FzfLua buffers<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sa", ":FzfLua lsp_code_actions<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sb", ":FzfLua git_branches<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sc", ":FzfLua git_commits<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sC", ":FzfLua git_bcommits<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sd", ":FzfLua git_hunks<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sg", ":FzfLua grep_cword<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sh", ":FzfLua helptags<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sp", ":FzfLua spell_suggest<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sq", ":FzfLua quickfix<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sr", ":FzfLua registers<CR>")
vim.keymap.set({ "n", "v" }, "<leader>ss", ":FzfLua git_status<CR>")
vim.keymap.set({ "n", "v" }, "<leader>st", ":FzfLua tabs<CR>")
vim.keymap.set({ "n", "v" }, "<leader>su", ":FzfLua lsp_references<CR>")
vim.keymap.set({ "n", "v" }, "<leader>sz", ":FzfLua builtin<CR>")
-- files
vim.keymap.set({ "n", "v" }, "<leader>e", ":Oil<CR>")
vim.keymap.set({ "n", "v" }, "<leader>E", ":Yazi<CR>")
-- treesitter incremental selection
vim.keymap.set("x", "v", "an", { remap = true })
vim.keymap.set("x", "V", "in", { remap = true })
-- git
vim.keymap.set({ "n", "v" }, "<leader>hb", ":Gitsigns blame<CR>")
vim.keymap.set({ "n", "v" }, "<leader>hd", ":Gitsigns preview_hunk_inline<CR>")
vim.keymap.set({ "n", "v" }, "<leader>hs", ":Gitsigns stage_hunk<CR>")
vim.keymap.set({ "n", "v" }, "<leader>hr", ":Gitsigns reset_hunk<CR>")
vim.keymap.set({ "n", "v" }, "<leader>hn", ":Gitsigns nav_hunk next<CR>")
vim.keymap.set({ "n", "v" }, "<leader>hp", ":Gitsigns nav_hunk prev<CR>")
vim.keymap.set({ "n", "v" }, "<leader>ht", ":Gitsigns toggle_word_diff<CR>")
-- devdocs
vim.keymap.set('n', '<leader>md', function()
    local devdocs = require("devdocs")
    local installedDocs = devdocs.GetInstalledDocs()
    vim.ui.select(installedDocs, {}, function(selected)
        if not selected then
            return
        end
        local docDir = devdocs.GetDocDir(selected)
        -- prettify the filename as you wish
        require('fzf-lua').files({ cwd = docDir })
    end)
end)

-- scripts
-- general purpose runners
-- ┌───────────────────┬──────────────┬──────────────────┬──────────────┬──────────────────┐
-- │ in / out          │ filter (xf)  │ to buffer (xb)   │ output (xo)  │ terminal (xt)    │
-- ├───────────────────┼──────────────┼──────────────────┼──────────────┼──────────────────┤
-- │ nothing           │              │ xb               │ xo           │ xt               │
-- │ selection         │ xf           │                  │ xo (sel)     │ xt (sel)         │
-- │ path (%)          │              │ xB (path)        │ xO (path)    │ xT (path)        │
-- │ cmd in buffer     │              │ xc (sh)          │ xC (peek)    │                  │
-- │                   │              │ xp (python)      │ xP (peek)    │                  │
-- └───────────────────┴──────────────┴──────────────────┴──────────────┴──────────────────┘
-- filter: pipe selection through command, replace
vim.keymap.set("v", "<leader>xf", ":!")
-- to buffer: insert command output at cursor
vim.keymap.set("n", "<leader>xb", ":r!")
vim.keymap.set("n", "<leader>xB", ':r! "%"<Left><Left><Left><Left>')
-- output: show output, dismiss with enter
vim.keymap.set("n", "<leader>xo", ":!")
vim.keymap.set("v", "<leader>xo", ":w !")
vim.keymap.set("n", "<leader>xO", ':! "%"<Left><Left><Left><Left>')
-- terminal: run in new pane
vim.keymap.set("n", "<leader>xt", ":te ")
vim.keymap.set("v", "<leader>xt", function()
    local s = math.min(vim.fn.line("v"), vim.fn.line("."))
    local e = math.max(vim.fn.line("v"), vim.fn.line("."))
    local sel = vim.api.nvim_buf_get_lines(0, s - 1, e, true)
    local cmd = vim.fn.input({ prompt = "Command: ", completion = "shellcmd" })
    if cmd == "" then return end
    local tmp = vim.fn.tempname()
    vim.fn.writefile(sel, tmp)
    vim.cmd("te " .. cmd .. " < " .. tmp)
end)
vim.keymap.set("n", "<leader>xT", ':te  "%"<Left><Left><Left><Left>')
-- command in buffer: execute current line/selection as a command
vim.keymap.set("n", "<leader>xc", function()
    local line = vim.api.nvim_get_current_line()
    local row = vim.fn.line(".")
    local output = vim.fn.system("sh", line)
    local lines = vim.split(output, "\n", { trimempty = true })
    if #lines == 0 then return end
    vim.api.nvim_buf_set_lines(0, row, row, true, lines)
    vim.cmd("normal! " .. (row + 1) .. "GV" .. (row + #lines) .. "G")
end)
vim.keymap.set("v", "<leader>xc", function()
    local s = math.min(vim.fn.line("v"), vim.fn.line("."))
    local e = math.max(vim.fn.line("v"), vim.fn.line("."))
    local sel = vim.api.nvim_buf_get_lines(0, s - 1, e, true)
    local output = vim.fn.system("sh", table.concat(sel, "\n"))
    local lines = vim.split(output, "\n", { trimempty = true })
    if #lines == 0 then return end
    vim.api.nvim_buf_set_lines(0, e, e, true, lines)
    local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
    vim.api.nvim_feedkeys(esc .. (e + 1) .. "GV" .. (e + #lines) .. "G", "n", false)
end)
vim.keymap.set("n", "<leader>xC", ':!<C-r><C-l><CR>')
vim.keymap.set("v", "<leader>xC", ":w !sh<CR>")
-- python in buffer: execute current line/selection as python
vim.keymap.set("n", "<leader>xp", function()
    local line = vim.api.nvim_get_current_line()
    local row = vim.fn.line(".")
    local output = vim.fn.system("python3", "print(" .. line .. ")")
    local lines = vim.split(output, "\n", { trimempty = true })
    if #lines == 0 then return end
    vim.api.nvim_buf_set_lines(0, row, row, true, lines)
    vim.cmd("normal! " .. (row + 1) .. "GV" .. (row + #lines) .. "G")
end)
vim.keymap.set("v", "<leader>xp", function()
    local s = math.min(vim.fn.line("v"), vim.fn.line("."))
    local e = math.max(vim.fn.line("v"), vim.fn.line("."))
    local sel = vim.api.nvim_buf_get_lines(0, s - 1, e, true)
    local source = table.concat(sel, "\n")
    local wrapper = "import ast\nfor node in ast.parse(" ..
        vim.fn.json_encode(source) .. ").body:\n exec(compile(ast.Interactive([node]),'','single'))"
    local output = vim.fn.system("python3", wrapper)
    local lines = vim.split(output, "\n", { trimempty = true })
    if #lines == 0 then return end
    vim.api.nvim_buf_set_lines(0, e, e, true, lines)
    local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
    vim.api.nvim_feedkeys(esc .. (e + 1) .. "GV" .. (e + #lines) .. "G", "n", false)
end)
vim.keymap.set("n", "<leader>xP", function()
    local line = vim.api.nvim_get_current_line()
    local output = vim.fn.system("python3", "print(" .. line .. ")")
    vim.api.nvim_echo({ { output } }, false, {})
end)
vim.keymap.set("v", "<leader>xP", function()
    local s = math.min(vim.fn.line("v"), vim.fn.line("."))
    local e = math.max(vim.fn.line("v"), vim.fn.line("."))
    local sel = vim.api.nvim_buf_get_lines(0, s - 1, e, true)
    local source = table.concat(sel, "\n")
    local wrapper = "import ast\nfor node in ast.parse(" ..
        vim.fn.json_encode(source) .. ").body:\n exec(compile(ast.Interactive([node]),'','single'))"
    local output = vim.fn.system("python3", wrapper)
    vim.api.nvim_echo({ { output } }, false, {})
end)

-- tmux seamless nav
for key, flag in pairs({ h = '-L', j = '-D', k = '-U', l = '-R' }) do
    vim.keymap.set({ 'n', 'i', 't' }, '<M-' .. key .. '>', function()
        local win = vim.api.nvim_get_current_win()
        vim.cmd.wincmd(key)
        -- Already at the edge, so move to the next tmux pane
        if win == vim.api.nvim_get_current_win() and vim.env.TMUX then
            vim.fn.system({ 'tmux', 'select-pane', '-t', vim.env.TMUX_PANE, flag })
        end
    end)
end
-- last window
vim.keymap.set({ 'n', 'i', 't' }, '<M-Bslash>', function()
    vim.cmd.wincmd('p')
end)

-- bespoke oneshots
vim.keymap.set({ "n", "v" }, "<leader>xa", ':te fa "%"<CR>i')
vim.keymap.set({ "n", "v" }, "<leader>xg",
    ":execute '!opn $(gtgh --upstream origin --path \"%\" --line' line('.') ')'<CR>")
vim.keymap.set({ "n", "v" }, "<leader>xG", ":execute '!opn $(gtgh --path \"%\" --line' line('.') ')'<CR>")

-- lsp
vim.keymap.set({ "n", "v" }, "<leader>lf", vim.lsp.buf.format)
vim.keymap.set({ "n", "v" }, "<leader>ld", vim.lsp.buf.definition)
vim.keymap.set({ "n", "v" }, "<leader>lt", vim.lsp.buf.type_definition)
vim.keymap.set("n", "<leader>lv", function()
    local on = vim.diagnostic.config().virtual_lines
    vim.diagnostic.config({ virtual_lines = not on and { current_line = true } or false })
end)

-- show error below line
vim.diagnostic.config({
    virtual_lines = { current_line = true },
    severity_sort = true,
    float = { border = "rounded", source = true },
})

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp", {}),
    callback = function(e)
        local client = assert(vim.lsp.get_client_by_id(e.data.client_id))
        if not client:supports_method("textDocument/willSaveWaitUntil")
            and client:supports_method("textDocument/formatting") then
            vim.api.nvim_create_autocmd("BufWritePre", {
                group = vim.api.nvim_create_augroup("lsp", { clear = false }),
                buffer = e.buf,
                callback = function()
                    vim.lsp.buf.format({ bufnr = e.buf, id = client.id, timeout_ms = 1000 })
                end
            })
        end
        if client.name == "clangd" then
            vim.keymap.set({ "n", "v" }, "<leader>la", ":LspClangdSwitchSourceHeader<CR>", { buffer = true })
        end
        if client.name == "glslls" then
            vim.keymap.set({ "n", "v" }, "<leader>lp", ":!bb glslViewer % -l<CR>", { buffer = true })
        end
        if client.name == "tinymist" then
            vim.keymap.set({ "n", "v" }, "<leader>lp", ":TypstPreview<CR>")
        end
    end
})

vim.lsp.config("clangd", { cmd = { "clangd", "--fallback-style=webkit" } })
vim.lsp.config("glslls", { cmd = { "glslls", "--stdin", "--target-env=opengl" } })
vim.lsp.config("lua_ls", { settings = { Lua = { workspace = { library = vim.api.nvim_get_runtime_file("", true) } } } }) -- for vim symbols
vim.lsp.config("nixd", { settings = { nixd = { formatting = { command = { "alejandra" } } } } })
vim.lsp.config("rust_analyzer", { settings = { ['rust-analyzer'] = { check = { command = 'clippy' } } } })
vim.lsp.config('sqls', { cmd = { "sqls", "-config", "sqls.yml" } })

-- disable completion for markdown
vim.api.nvim_create_autocmd('BufEnter', {
    pattern = '*.md',
    callback = function()
        vim.b.completion = false
    end,
})

-- quickfix binds
vim.api.nvim_create_autocmd("BufWinEnter", {
    group = vim.api.nvim_create_augroup("qf", {}),
    callback = function()
        if vim.bo.buftype == "quickfix" then
            vim.keymap.set("n", "dd", function()
                local idx = vim.fn.line('.')
                local qflist = vim.fn.getqflist()
                table.remove(qflist, idx)
                vim.fn.setqflist(qflist, 'r')
            end, { buffer = true })
        end
    end,
})

-- debugger
local dap = require("dap")
vim.keymap.set("n", "<leader>dn", ":DapNew<CR>")
vim.keymap.set("n", "<leader>dt", dap.terminate)
vim.keymap.set("n", "<leader>dr", dap.restart)
vim.keymap.set("n", "<leader>dR", dap.run_last)
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint)
vim.keymap.set("n", "<leader>dl", function() dap.set_breakpoint(nil, nil, vim.fn.input("log point message: ")) end)
vim.keymap.set("n", "<leader>dc", dap.continue)
vim.keymap.set({ "n", "v" }, "<leader>dh", require("dap.ui.widgets").hover)
vim.keymap.set("n", "<leader>dv", ":DapViewToggle<CR>")
vim.keymap.set("n", "<leader>dV", dap.repl.toggle)

-- TODO remove when on_session config is verified
vim.keymap.set("n", "<leader><Down>", dap.step_over)
vim.keymap.set("n", "<leader><Right>", dap.step_into)
vim.keymap.set("n", "<leader><Left>", dap.step_out)
vim.keymap.set("n", "<leader><Up>", dap.restart_frame)
if not dap.listeners.on_session then
    dap.listeners.on_session = {}
end
dap.listeners.on_session["keymaps-and-dapview"] = function(old, new)
    local dapview = require("dap-view")
    if new and not old then
        dapview.open()
        vim.keymap.set("n", "<Down>", dap.step_over)
        vim.keymap.set("n", "<Right>", dap.step_into)
        vim.keymap.set("n", "<Left>", dap.step_out)
        vim.keymap.set("n", "<Up>", dap.restart_frame)
    elseif old and not new then
        dapview.close()
        vim.keymap.del("n", "<Down>")
        vim.keymap.del("n", "<Right>")
        vim.keymap.del("n", "<Left>")
        vim.keymap.del("n", "<Up>")
    end
end
