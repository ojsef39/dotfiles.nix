---
description: "Applies globally."
applyTo: "**"
---

## GitHub

Prefer the GitHub MCP server (`mcp__plugin_hm_github-mcp-server__*`) over `gh` CLI calls for GitHub operations.
Only fall back to `gh` if the required operation has no MCP equivalent.

## Nix environment

This system uses Nix. If a tool is not in PATH, run it with:
`nix run nixpkgs#<package> -- [args]`

Pass `--option post-build-hook ""` to every `nix build`, `nix run`, `nix shell` and `nix develop` you run yourself. Nix's post-build hook pushes each build to the Cachix cache, which slows test builds and uploads them.

## Positive control

Make sure your commands actually work!
Example: empty grep output doesn't necessarily mean clean; it can also mean your command was just wrong.

## Notifications (ignore if you have native notification feature)

When a long task finishes or you need to alert the user:

- **Inside Rex** (`REX_BLOCK` is set): don't run `send-cooking`, Rex already notifies when you finish or need input.

## Rex session naming

Run the rename as a standalone Bash call, exactly `rex session rename <label>`. Never chain it (`;`, `&&`, `|`, `cd ... &&`) or add redirects or other commands: only the exact form is allowlisted, anything else prompts for approval.
- **Default**: run `send-cooking` to send a local macOS alert.
