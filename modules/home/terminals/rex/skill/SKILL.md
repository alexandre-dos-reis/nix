---
name: rex-helpers
description: Inside Rex ($REX_BLOCK set), run helper Claude agents and long commands (builds, test suites, dev servers, anything over ~30s) in minimized floating panes the user can open from Renux's sidebar. Use when asked to launch helpers, reviewers or parallel agents, or before running a long command.
---

# Rex helpers

Only when `$REX_BLOCK` is set. Otherwise use your normal tools.

`rex-helper LABEL -- COMMAND...` starts COMMAND in a minimized floating pane of
your Rex window and prints its block ID. Renux lists it indented under your
window; the user clicks it to watch, scroll or type into it, and minimizes it
again with ctrl+o. Give each pane a short,
distinct label (`tests`, `triage-a`): it is what the sidebar shows.

## Long commands

```sh
id=$(rex-helper tests -- npm test)
rex wait "$id"                       # exit status of the command; run it with run_in_background
rex capture -b "$id" --trim | tail -n 200
```

Once you have read the output: exit status 0, close the pane with
`rex block close "$id"`; anything else, leave it open for the user and say so.
Never close a helper agent's pane unless the user asks.

## Helper agents

Start each helper as its own interactive Claude, with its whole task in the
prompt. It answers by writing a file and typing one line into your pane, which
reaches you as a user message: do not poll it.

```sh
dir="${XDG_RUNTIME_DIR:-/tmp}/rex-helpers"; mkdir -p "$dir"
rex-helper triage-a -- claude "$(cat <<EOF
<task>…what to do, scope, read-only or not, what to report…</task>
When done, write your report to $dir/triage-a.md, then run exactly:
rex send -b "\$PARENT_BLOCK" 'helper triage-a done: $dir/triage-a.md' && rex send-key -b "\$PARENT_BLOCK" enter
EOF
)"
```

- Say in the task whether the helper may change files; independent reviewers
  should be told not to coordinate with each other.
- A helper may stop on a permission prompt. The agent board shows it as
  needing attention; tell the user if a helper is silent for long.
- Read each report file when its line arrives, then answer the user.
