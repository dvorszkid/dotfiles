-- Server options go into opts.servers: LazyVim merges them with its own defaults
-- and the extras (clangd, rust, ...), and passes them to vim.lsp.config().
-- (Do not use opts.setup with require("lspconfig").xxx.setup(): that API is
-- deprecated, and it discards all LazyVim options for the server.)
-- rust-analyzer: the LazyVim rust extra runs it through rustaceanvim, with allFeatures = true.
return {
  "nvim-lspconfig",
  opts = {
    inlay_hints = {
      enabled = false,
      --exclude = { "cpp" },
    },
    servers = {
      clangd = {
        cmd = {
          "clangd",
          "--clang-tidy",
          "--header-insertion=never",
          "--completion-style=detailed",
          "--all-scopes-completion",
          "--function-arg-placeholders",
          "--background-index",
        },
        -- This list replaces the keys of the LazyVim clangd extra, so <leader>ch is repeated here
        keys = {
          { "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", desc = "Switch Source/Header (C/C++)" },
          { "<F4>", "<cmd>LspClangdSwitchSourceHeader<cr>", desc = "Navigation Switch to header/source" },
        },
      },
      lua_ls = {
        settings = {
          Lua = {
            diagnostics = {
              globals = { "hs" },
            },
            workspace = {
              -- lazydev.nvim adds the Neovim runtime and the plugins
              library = {
                "/usr/share/hypr/stubs",
                "/Applications/Hammerspoon.app/Contents/Resources/extensions/hs",
              },
            },
          },
        },
      },
      powershell_es = {
        settings = {
          powershell = {
            codeFormatting = {
              -- Preset = "Custom", -- based on Visual Studio Code default settings
              AddWhitespaceAroundPipe = true,
              AlignPropertyValuePairs = true,
              AutoCorrectAliases = false,
              AvoidSemicolonsAsLineTerminators = false,
              IgnoreOneLineBlock = true,
              NewLineAfterCloseBrace = true,
              NewLineAfterOpenBrace = true,
              OpenBraceOnSameLine = true,
              PipelineIndentationStyle = "NoIndentation",
              TrimWhitespaceAroundPipe = false,
              UseConstantStrings = false,
              UseCorrectCasing = false,
              WhitespaceAfterSeparator = true,
              WhitespaceAroundOperator = true,
              WhitespaceBeforeOpenBrace = true,
              WhitespaceBeforeOpenParen = true,
              WhitespaceBetweenParameters = false,
              WhitespaceInsideBrace = false,
            },
          },
        },
      },
    },
  },
}
