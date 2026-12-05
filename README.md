# Claude Accounts for Rex

A Rex plugin that starts Claude Code in a new pane, logged in to the account
you pick. Panes with different accounts run at the same time.

## Use

In a pane, press `ctrl+alt+shift+c`, or run **Claude Code: Start With
Account…** from the command palette. Pick an account. Claude Code opens to the
right, in the same directory. The pane has the account's name as its label.

A script can skip the question:

```sh
rex do claude_accounts_start account=Main20X
```

## How it works

The accounts come from `~/.claude-accounts/accounts.json`, the list that the
Claude Accounts menu bar app keeps. Each account is a config folder.

The plugin starts `claude` with `CLAUDE_SECURESTORAGE_CONFIG_DIR` set to the
folder. Claude Code then uses the Keychain item
`Claude Code-credentials-<first 8 hex digits of sha256(folder)>`. For
`~/.claude` the variable is empty, which selects the plain
`Claude Code-credentials` item. Each running session keeps its own login, and
a token refresh writes back to that session's item only. Settings, skills and
history stay shared in `~/.claude`.

## Install

Requires Rex API revision 17 or later and [rexd](https://github.com/tornikegomareli/rexd).

```sh
rexd install ./rex-claude-accounts
```
