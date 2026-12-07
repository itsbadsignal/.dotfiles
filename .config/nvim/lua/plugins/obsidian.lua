return {
  "obsidian-nvim/obsidian.nvim",
  version = "*",
  ft = "markdown",
  opts = {
    workspaces = { { name = "notes", path = "~/notes" } },
    notes_subdir = "0-inbox",
    new_notes_location = "notes_subdir",
    daily_notes = { folder = "daily", template = "daily.md" },
    templates = { folder = "templates" },
  },
  keys = {
    { "<leader>on", "<cmd>Obsidian new<cr>", desc = "New note" },
    { "<leader>os", "<cmd>Obsidian search<cr>", desc = "Search notes" },
    { "<leader>ob", "<cmd>Obsidian backlinks<cr>", desc = "Backlinks" },
    { "<leader>od", "<cmd>Obsidian today<cr>", desc = "Daily note" },
  },
}
