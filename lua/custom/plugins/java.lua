-- [[ Java ]]
-- Java LSP is handled by nvim-jdtls (instead of the `servers` table in `custom.plugins.lsp`),
-- which starts/attaches its own eclipse.jdt.ls instance per project.
--
-- The server is installed with Homebrew, not Mason:
--    brew install jdtls
-- (Mason's jdtls package points at a snapshot build that Eclipse has since deleted, so it fails to download.)
-- The Homebrew wrapper runs jdtls on $JAVA_HOME, falling back to Homebrew's openjdk. jdtls needs Java 21+.

local gh = require('custom.util').gh

vim.pack.add { gh 'mfussenegger/nvim-jdtls' }

-- Files that mark the root of a Java project, highest priority first.
-- Build wrappers, Gradle settings and `.git` sit at the top of a multi-module project,
-- so they win over the nearest `pom.xml`/`build.gradle`, which may belong to a submodule.
local root_markers = {
  { 'mvnw', 'gradlew', 'settings.gradle', 'settings.gradle.kts', '.git' },
  { 'pom.xml', 'build.gradle', 'build.gradle.kts' },
}

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('custom-jdtls', { clear = true }),
  pattern = 'java',
  callback = function(event)
    local root_dir = vim.fs.root(event.buf, root_markers) or vim.fn.getcwd()

    -- Each project gets its own jdtls workspace directory (index and build state).
    -- The path hash keeps two projects with the same folder name apart.
    local project_name = vim.fn.fnamemodify(root_dir, ':t') .. '-' .. vim.fn.sha256(root_dir):sub(1, 8)
    local workspace_dir = vim.fs.joinpath(vim.fn.stdpath 'data', 'jdtls-workspace', project_name)

    require('jdtls').start_or_attach {
      cmd = { 'jdtls', '-data', workspace_dir },
      root_dir = root_dir,
      -- nvim-jdtls starts the client with `vim.lsp.start`, which ignores `vim.lsp.config('*')`,
      -- so blink.cmp's completion capabilities have to be passed in here.
      capabilities = require('blink.cmp').get_lsp_capabilities(),
      settings = {
        java = {
          inlayHints = { parameterNames = { enabled = 'all' } },
          signatureHelp = { enabled = true },
          contentProvider = { preferred = 'fernflower' },
          format = {
            -- onType = {
            --   enabled = true,
            -- },
            enabled = false,
            -- settings = {
            --   url = 'https://raw.githubusercontent.com/google/styleguide/gh-pages/eclipse-java-google-style.xml',
            -- },
          },
        },
      },
    }
  end,
})
