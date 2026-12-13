-- RACKET
-- require('lspconfig').racket_langserver.setup {} Old way
vim.lsp.config("racket_langserver", {
  cmd = { "racket", "--lib", "racket-langserver" },
  filetypes = { "racket", "scheme" },
  root_ = { ".git" },
})

vim.lsp.config("html", {
  filetypes = {
    "html",
    "templ",
  },
})

vim.lsp.enable("racket_langserver")
vim.lsp.enable("templ")
vim.lsp.enable("gleam")
vim.lsp.enable("hls")

vim.lsp.enable("metals")

vim.lsp.config("qmlls", {
  cmd = { "/usr/lib/qt6/bin/qmlls", "-E" },
})
vim.lsp.enable("qmlls")

-- would this be a virus ?? i hope  not
vim.filetype.add({ extension = { jai = "jai" } })
vim.lsp.config("jailsp", {
  cmd = { "jailsp" },
  filetypes = { "jai", "toml" },
  root_dir = function(bufnr, on_dir)
    local toml = vim.bo[bufnr].filetype == "toml"
    if toml and vim.fs.basename(vim.api.nvim_buf_get_name(bufnr)) ~= "jacket.toml" then
      return
    end
    on_dir(vim.fs.root(bufnr, { "jacket.toml", ".git" }))
  end,
})
vim.lsp.enable("jailsp")
-- https://www.youtube.com/watch?v=oBiBEx7L000
--h lspconfig-all
