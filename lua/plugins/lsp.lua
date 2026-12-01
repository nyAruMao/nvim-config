return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "hrsh7th/nvim-cmp",
      "hrsh7th/cmp-nvim-lsp",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    event = { "BufReadPre", "BufNewFile" },
    init = function()
      local descriptions = {
        gra = "Code actions",
        gri = "Go to implementation",
        grn = "Rename symbol",
        grr = "Find references",
        grt = "Go to type definition",
        grx = "Run CodeLens action",
      }
      for _, mode in ipairs({ "n", "x" }) do
        for key, desc in pairs(descriptions) do
          local mapping = vim.fn.maparg(key, mode, false, true)
          if mapping.lhs then
            mapping.desc = desc
            vim.fn.mapset(mapping)
          end
        end
      end
    end,
    config = function()
      local caps = require("cmp_nvim_lsp").default_capabilities()
      -- ---- servers ----------------------------------------------------
      vim.lsp.config("*", { capabilities = caps })
      vim.lsp.config("clangd", {
        cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy",
          "--header-insertion=never",
          "--query-driver=/home/emanon/.espressif/tools/**/bin/*-elf-*",
          -- one flag, comma-separated
          -- "--query-driver=/path/one/*-elf-gcc,/path/two/*-none-eabi-gcc,/path/three/*"
        },
        settings = {
          clangd = {
            InlayHints = {
              Enabled = true,
              ParameterNames = true,
              DeducedTypes = true,
              Designators = true,
            },
          },
        },
      })
      vim.lsp.config("gopls", {
        settings = {
          gopls = {
            gofumpt = true,
            staticcheck = true,
            usePlaceholders = true,
          },
        },
      })
      vim.lsp.config("rust_analyzer", {
        settings = {
          ["rust-analyzer"] = {
            cargo = { buildScripts = { enable = true } },
            procMacro = { enable = true },
            check = { command = "clippy" },
          },
        },
      })
      vim.lsp.enable({ "clangd", "gopls", "pyright", "neocmake", "racket_langserver", "rust_analyzer" })
      -- ---- diagnostics ------------------------------------------------
      vim.diagnostic.config({
        virtual_lines = { current_line = true },
        float = { border = "rounded", source = true },
        severity_sort = true,
        signs = true,
        underline = true,
      })
      -- ---- completion -------------------------------------------------
      local cmp = require("cmp")
      cmp.setup({
        snippet = {
          expand = function(args) require("luasnip").lsp_expand(args.body) end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"]      = cmp.mapping.confirm({ select = true }),
          ["<Tab>"]     = cmp.mapping.select_next_item(),
          ["<S-Tab>"]   = cmp.mapping.select_prev_item(),
        }),
        sources = { { name = "nvim_lsp" }, { name = "luasnip" } },
      })
      -- ---- keymaps ----------------------------------------------------
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local function opts(desc)
            return { buffer = ev.buf, desc = desc }
          end

          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts("Go to definition"))
          vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts("Go to declaration"))
          vim.keymap.set("n", "K", function()
            vim.lsp.buf.hover({ border = "rounded", max_height = 20, max_width = 100 })
          end, opts("Show hover documentation"))
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts("Rename symbol"))
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts("Code actions"))
          vim.keymap.set("n", "<leader>f", function() vim.lsp.buf.format() end, opts("Format buffer"))
          -- inlay hints
          if vim.lsp.inlay_hint then
            vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
            vim.keymap.set("n", "<leader>ih", function()
              local b = { bufnr = ev.buf }
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(b), b)
            end, opts("Toggle inlay hints"))
          end
          -- diagnostics
          vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, opts("Show diagnostics"))
          vim.keymap.set("n", "<leader>q", vim.diagnostic.setqflist, opts("Send diagnostics to quickfix"))
          vim.keymap.set("n", "[d", function()
            vim.diagnostic.jump({ count = -1, float = true })
          end, opts("Previous diagnostic"))
          vim.keymap.set("n", "]d", function()
            vim.diagnostic.jump({ count =  1, float = true })
          end, opts("Next diagnostic"))
          vim.keymap.set("n", "<leader>y", function()
            local d = vim.diagnostic.get(0, { lnum = vim.fn.line(".") - 1 })
            if #d == 0 then return end
            local msgs = {}
            for _, v in ipairs(d) do table.insert(msgs, v.message) end
            vim.fn.setreg("+", table.concat(msgs, "\n"))
          end, opts("Copy line diagnostics to clipboard"))
        end,
      })
    end,
  },
}
