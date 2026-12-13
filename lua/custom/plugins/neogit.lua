return {
  {
    "NeogitOrg/neogit",
    lazy = true,

    dependencies = {
      -- "sindrets/diffview.nvim",
      -- "ibhagwan/fzf-lua",
      "nvim-telescope/telescope.nvim",
      "esmuellert/codediff.nvim", -- optional
    },

    cmd = "Neogit",

    keys = {
      { "<leader>nn", "<cmd>Neogit<cr>", desc = "Show Neogit UI" },
    },

    opts = {
      integrations = {
        diffview = true,
        fzf_lua = true,
      },
      graph_style = "kitty",
      diff_viewer = "codediff",
      -- diff_viewer = "diffview",
    },
  },
}
