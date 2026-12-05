return {
  {
    "nvim-mini/mini.starter",
    opts = function(_, opts)
      opts = opts or {}
      opts.items = opts.items or {}
      table.insert(opts.items, {
        name = "Projects",
        action = [[lua Snacks.picker.projects()]],
        section = string.rep(" ", 22) .. "Telescope",
      })
      return opts
    end,
  },
}
