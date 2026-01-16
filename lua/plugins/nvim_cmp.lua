return {
  "hrsh7th/nvim-cmp",
  event = "InsertEnter", -- Load only when entering insert mode to speed up startup
  dependencies = {
    "hrsh7th/cmp-buffer",       -- Source for text in current buffer
    "hrsh7th/cmp-path",         -- Source for file system paths
    "hrsh7th/cmp-nvim-lsp",     -- Source for LSP
    "L3MON4D3/LuaSnip",         -- Snippet engine
    "saadparwaiz1/cmp_luasnip", -- Adapter for LuaSnip
    "rafamadriz/friendly-snippets", -- Pre-configured snippets for many languages
    "onsails/lspkind.nvim",     -- (Optional) Adds icons to completion menu
  },
  config = function()
    local cmp = require("cmp")
    local luasnip = require("luasnip")

    -- Load vscode-style snippets from friendly-snippets
    require("luasnip.loaders.from_vscode").lazy_load()

    cmp.setup({
      completion = {
        completeopt = "menu,menuone,preview,noselect",
      },
      -- Configure how snippets are expanded
      snippet = {
        expand = function(args)
          luasnip.lsp_expand(args.body)
        end,
      },
      -- Key mappings
      mapping = cmp.mapping.preset.insert({
        ["<C-k>"] = cmp.mapping.select_prev_item(), -- Previous suggestion
        ["<C-j>"] = cmp.mapping.select_next_item(), -- Next suggestion
        ["<C-b>"] = cmp.mapping.scroll_docs(-4),    -- Scroll docs up
        ["<C-f>"] = cmp.mapping.scroll_docs(4),     -- Scroll docs down
        ["<C-Space>"] = cmp.mapping.complete(),     -- Trigger completion manually
        ["<C-e>"] = cmp.mapping.abort(),            -- Close completion window
        ["<CR>"] = cmp.mapping.confirm({ select = false }), -- Confirm selection
      }),
      -- Sources for autocompletion
      sources = cmp.config.sources({
        { name = "nvim_lsp" }, -- LSP suggestions
        { name = "luasnip" },  -- Snippets
        { name = "path" },     -- File paths
      }, {
        { name = "buffer" },   -- Text from current buffer (fallback)
      }),
      -- (Optional) Configure lspkind for icons
      formatting = {
        format = require("lspkind").cmp_format({
          maxwidth = 50,
          ellipsis_char = "...",
        }),
      },
    })
  end,
}
