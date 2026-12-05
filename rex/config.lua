-- Start Claude Code in a new pane, logged in to the account you pick.
--
-- The accounts are the ones in ~/.claude-accounts/accounts.json, the list the
-- Claude Accounts menu bar app keeps. Each account is a config folder.
-- Claude Code keeps one Keychain login per folder, so panes with different
-- accounts run side by side.

local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"
local HOME = os.getenv("HOME")
local ACCOUNTS = HOME .. "/.claude-accounts/accounts.json"

local function read_accounts()
  local file = io.open(ACCOUNTS)
  if not file then
    return {}
  end
  local accounts = rex.json.decode(file:read("*a"))
  file:close()
  return accounts
end

local function tilde(path)
  if path:sub(1, #HOME) == HOME then
    return "~" .. path:sub(#HOME + 1)
  end
  return path
end

rex.action{
  name = "claude_accounts_start",
  title = "Claude Code: Start With Account…",
  args = { account = "string?" },
  run = function(ctx, args)
    local accounts = read_accounts()
    local items = {}
    for _, account in ipairs(accounts) do
      items[#items + 1] = { id = account.configDir, title = account.name, subtitle = tilde(account.configDir), icon = "person" }
    end

    -- A script can pass the account, as a name or a folder, and skip the question.
    local choice = args.account or rex.ui.pick{
      title = "Claude Code account",
      placeholder = "Filter accounts",
      confirm = "Start Claude Code",
      items = items,
    }
    if choice == nil then
      return
    end
    local picked
    for _, account in ipairs(accounts) do
      if account.configDir == choice or account.name == choice then
        picked = account
      end
    end
    if not picked then
      error("no account " .. choice .. " in " .. ACCOUNTS)
    end

    -- An empty value selects the plain "Claude Code-credentials" Keychain login,
    -- the one ~/.claude uses. A folder, even ~/.claude, selects
    -- "Claude Code-credentials-<hash of the folder>".
    local storage = picked.configDir == HOME .. "/.claude" and "" or picked.configDir

    -- Start where the current pane's program is, so Claude Code opens the same project.
    local process = rex.block.call(TERMINAL, "process", { block_id = ctx.block_id })
    local cwd = process and process.foreground and process.foreground.cwd

    return rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = "horizontal",
      side = "after",
      focus = true,
      layout = rex.layout.block{
        flavor = SHELL,
        label = picked.name,
        options = {
          command = { "/usr/bin/env", "CLAUDE_SECURESTORAGE_CONFIG_DIR=" .. storage, "claude" },
          -- Read ~/.zshrc too, so `claude` is the same program your terminals run.
          interactive = true,
          cwd = cwd,
        },
      },
    }
  end,
}

-- Keys in the user's init.lua win over this one.
rex.bind("ctrl+alt+shift+c", "claude_accounts_start")
