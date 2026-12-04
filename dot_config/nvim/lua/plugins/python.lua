return {
  -- type-checking LSP (ruff is already wired as lint LSP by the python extra)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        basedpyright = {
          settings = {
            basedpyright = {
              analysis = {
                typeCheckingMode = "basic",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "openFilesOnly",
              },
            },
          },
        },
        -- force ruff to use your project's line length so nvim never
        -- falls back to a default when it misses pyproject.toml
        ruff = {
          settings = { ["line-length"] = 89 },
        },
        pylsp = { enabled = false },
      },
    },
  },
}
