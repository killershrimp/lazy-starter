return {
  "dense-analysis/ale",
  config = function()
    local g = vim.g

    -- cbh-os CI runs these autofixers (see ~/code/cbh-os):
    --   Python  -> ruff check (lint --fix) + ruff format   (.pre-commit-config.yaml, pyproject.toml)
    --   TS/JS   -> oxlint (--fix) + oxfmt                   (package.json: "lint": "oxlint", "format": "oxfmt")
    -- ALE ships ruff/ruff_format natively; oxlint/oxfmt are registered as custom
    -- fixers below since ALE has no built-in support for them.

    -- ALE has no native oxlint/oxfmt support, so register custom fixers that
    -- resolve the project-local node_modules/.bin binaries (matching how CI's
    -- `pnpm lint` / `pnpm format` invoke them).
    vim.cmd([[
      call ale#Set('javascript_oxfmt_executable', 'oxfmt')
      call ale#Set('javascript_oxfmt_use_global', get(g:, 'ale_use_global_executables', 0))
      call ale#Set('javascript_oxlint_executable', 'oxlint')
      call ale#Set('javascript_oxlint_use_global', get(g:, 'ale_use_global_executables', 0))

      function! AleOxfmtFix(buffer) abort
        let l:executable = ale#path#FindExecutable(a:buffer, 'javascript_oxfmt', [
        \   'node_modules/.bin/oxfmt',
        \])

        " oxfmt reads the buffer from stdin (ALE pipes it) and writes the
        " formatted result to stdout; --stdin-filepath lets it pick the parser.
        return {
        \   'command': ale#Escape(l:executable) . ' --stdin-filepath=%s',
        \}
      endfunction

      function! AleOxlintFix(buffer) abort
        let l:executable = ale#path#FindExecutable(a:buffer, 'javascript_oxlint', [
        \   'node_modules/.bin/oxlint',
        \])

        " oxlint --fix has no stdin mode, so fix a temp copy in place and read
        " it back. cwd is the file's real dir so oxlint discovers the project's
        " oxlint.config.ts.
        return {
        \   'command': ale#Escape(l:executable) . ' --fix %t',
        \   'read_temporary_file': 1,
        \   'cwd': fnamemodify(bufname(a:buffer), ':p:h'),
        \}
      endfunction

      let s:ox_filetypes = ['javascript', 'javascriptreact', 'typescript', 'typescriptreact']
      call ale#fix#registry#Add('oxfmt', 'AleOxfmtFix', s:ox_filetypes, 'Format with oxfmt')
      call ale#fix#registry#Add('oxlint', 'AleOxlintFix', s:ox_filetypes, 'Fix with oxlint --fix')
    ]])

    g.ale_linters = {
      c = { "clangd" },
      cpp = { "clangd" },
      css = { "prettier" },
      html = { "prettier" },
      lua = { "lua_language_server" },
      python = { "ruff" },
    }
    -- oxlint runs before oxfmt (and ruff check before ruff format) so the
    -- formatter always has the final say, matching CI's lint-then-format order.
    g.ale_fixers = {
      c = { "clang-format", "clangtidy" },
      cpp = { "clang-format", "clangtidy" },
      css = { "prettier" },
      html = { "prettier" },
      java = { "google_java_format" },
      javascript = { "oxlint", "oxfmt" },
      javascriptreact = { "oxlint", "oxfmt" },
      typescript = { "oxlint", "oxfmt" },
      typescriptreact = { "oxlint", "oxfmt" },
      python = { "ruff", "ruff_format" },
    }

    g.ale_c_clangformat_style_options = "--style=Google"
    g.ale_cpp_clangformat_style_options = "--style=Google"

    g.ale_fix_on_save = 1
    g.ale_completion_enabled = 1

    g.ale_java_eclipselsp_path = "/Users/ayun/.config/eclipse.jdt.ls"
    g.ale_java_eclipselsp_executable = "/Users/ayun/.jenv/shims/java"

    vim.keymap.set("n", "<leader>af", function()
      vim.g.ale_fix_on_save = not vim.g.ale_fix_on_save
      print("ALE auto-fix: " .. (vim.g.ale_fix_on_save and "ON" or "OFF"))
    end, { noremap = true, silent = true, desc = "Toggle ALE fix on save" })
  end,
}
