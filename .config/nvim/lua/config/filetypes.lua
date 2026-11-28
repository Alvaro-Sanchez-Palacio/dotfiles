-- Salesforce files are not in Neovim's default filetype list.
-- Visualforce is edited as HTML: the HTML parser is registered below,
-- and the HTML language server is told about the filetype in the LSP setup.
vim.filetype.add({
  extension = {
    cls = "apex",
    trigger = "apex",
    page = "visualforce",
    component = "visualforce",
  },
})

vim.treesitter.language.register("html", "visualforce")
