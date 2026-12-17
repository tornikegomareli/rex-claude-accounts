# rex-claude-accounts

A [Rex](https://www.superlogical.com/rex/docs) plugin. Press `ctrl+alt+shift+c`,
pick an account, and Claude Code opens in a new pane, logged in to that account.
Panes with different accounts run at the same time.
Press `ctrl+alt+shift+w` to open it in a new window instead.

## Install

```sh
rexd install tornikegomareli/rex-claude-accounts
```

## Accounts

List them in `~/.claude-accounts/accounts.json`. Each account is a folder.

```json
[
  { "name": "Personal", "configDir": "/Users/you/.claude" },
  { "name": "Work", "configDir": "/Users/you/.claude-work" }
]
```

To log in to an account, start it with the plugin and run `/login` once.

## How it works

The plugin runs `claude` with `CLAUDE_SECURESTORAGE_CONFIG_DIR` set to the
account's folder. Claude Code keeps one Keychain login per folder. Settings,
skills and history stay shared in `~/.claude`.
