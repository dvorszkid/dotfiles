return {
  "mfussenegger/nvim-lint",
  opts = {
    linters = {
      -- Use prepend_args, not args: args replaces the "-" (stdin) argument of
      -- nvim-lint, and then markdownlint-cli2 lints nothing.
      ["markdownlint-cli2"] = {
        prepend_args = { "--config", vim.fn.stdpath("config") .. "/lua/plugins/.markdownlint-cli2.yaml" },
      },
    },
  },
}
