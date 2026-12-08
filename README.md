# ClaudeBar

A status line for [Claude Code](https://claude.com/claude-code) that shows your subscription usage without leaving the terminal.

```
Sonnet 5.5 | ctx 6% | 1% ░░░░░░░░░░ ↻ 2h 10m | 15% ██░░░░░░░░ ↻ 2d 22h
```

| Field | Meaning |
|---|---|
| `ctx` | % of the context window used |
| First bar | Usage of the 5-hour window, time until reset |
| Second bar | Weekly usage, time until reset |

Bars are green, yellow from 75% and red from 90%.

## Installation

Requires `jq` and `bash`.

```bash
curl -fsSL https://raw.githubusercontent.com/byblinder/ClaudeBar/main/install.sh | bash
```

Or by cloning:

```bash
git clone https://github.com/byblinder/ClaudeBar && bash ClaudeBar/install.sh
```

This copies the script to `~/.claude/claudebar.sh` and sets `statusLine` in `~/.claude/settings.json` (a backup is saved as `settings.json.bak`). Restart Claude Code.

## Notes

- Usage bars only appear with a subscription (Pro/Max) and after the first response of the session. With an API key there are no limits to show.
- It only uses the data Claude Code passes to the status line (`rate_limits`). Extra credits or exceptional resets are not available there.
- Works on macOS and Linux. On Windows, through WSL or Git Bash.

## License

MIT
