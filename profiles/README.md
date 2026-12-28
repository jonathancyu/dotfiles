# Mac dotfiles

Use Git, Zsh and a recent mise with `mise bootstrap repos` and `mise dot`.
Clone into ~/dotfiles. On the Air install standalone mise in ~/.local/bin first.
The Air profile manages the tools and applications listed below.
Review the checkout before trusting it.

```sh
export PATH="$HOME/.local/bin:$PATH"
cd ~/dotfiles
git submodule update --init .tmux/plugins/tpm .config/kitty/catppuccin-kitty
mise trust
mise -E air dot apply ~/.config/mise/config.toml
MISE_NPM_PACKAGE_MANAGER=npm MISE_NPM_SHELL_OUT=true mise -E air install
mise -E air bootstrap --dry-run
mise -E air bootstrap
```

On the Pro, use mise with support for `mise dot`. Review the shared and Pro manifests before trusting those two files. Keep the existing global config backed up if present.

```sh
cd ~/dotfiles
mise -E pro dot apply ~/.config/mise/config.toml
mise -E pro install
mise -E pro bootstrap --dry-run
mise -E pro bootstrap
```

The Pro uses Homebrew for mise, tmux, Neovim and native utilities. Docker Desktop stays under IT management. On Air install Docker Desktop separately if needed. Keep Git identity, credentials, per-account shell helpers and keys outside this repository. The optional Pro file ~/.config/dotfiles/pro.local.zsh holds local aliases including the asl helper used by tmux Alt-A. Restrict it to the owner.

The air-tools and pro-tools manifests define machine defaults. Project pins take precedence through mise shims. Both profiles include cloudflared. Use local Wrangler dependencies for Workers. The global Kitty theme is Catppuccin Macchiato. Air installs Kitty and keeps Rex as the default terminal. The Pro uses Kitty, links the existing tmux tree and loads the shared shell through profiles/pro.zshrc. Keep Raycast, ChatGPT, Cursor (Grok Build) and T3 Code Nightly installed through their existing channels.

## AeroSpace shortcuts

Mise renders `profiles/aerospace.toml.tera` into `~/.aerospace.toml`.
Edit the template for bindings and the `[vars]` tables for app names.
The base settings in `mise.toml` apply unless a profile overrides them.

| Profile | Ctrl-T | Ctrl-Tab | Ctrl-Shift-C |
| --- | --- | --- | --- |
| Default | kitty | Grok Build | Codex |
| `mise.air.toml` | Rex | ChatGPT | Codex |
| `mise.pro.toml` | kitty | Grok Build | ChatGPT |

## Automatic AeroSpace reload

Bootstrap installs the user LaunchAgent `dev.mise.dotfiles-aerospace`.
It starts at login and runs `mise watch` in ~/dotfiles, using the profile
selected at installation. The agent records the path of the mise executable used to install it.
Save the template, mise.toml or the active profile to render and reload
AeroSpace. A rejected reload restores the previous file. Edit the sources,
since another save can overwrite edits to ~/.aerospace.toml.

Run these from ~/dotfiles with `-E pro` instead of `-E air` on the Pro.
Reapply the agent after changing its definition or switching profiles.

```sh
mise -E air bootstrap macos launchd-agents apply
mise -E air bootstrap macos launchd-agents status
tail -f ~/Library/Logs/dotfiles-aerospace.log
```

For a one-off refresh use `mise -E air run --force aerospace-sync`.
Always specify the profile when applying. Plain `mise dot apply` uses
the default apps.

On a Mac that still has the old repo symlink, remove just that link before
the first apply. Preserve any edits in the checkout before updating it.

```sh
if [ "$(readlink ~/.aerospace.toml)" = "$HOME/dotfiles/.aerospace.toml" ]; then
  unlink ~/.aerospace.toml
fi
```

## Air software

- `profiles/air-tools.toml` links to `~/.config/mise/config.toml`. Edit the
  version pins there and run `mise install` from home. Project pins take
  precedence. Zsh uses mise shims.
- `mise.air.toml` declares AeroSpace, Kitty, Spotify, Google Drive and
  JetBrains Mono Nerd Font. Preview with `mise -E air bootstrap packages apply --dry-run`,
  then run `mise -E air bootstrap packages apply` in an interactive terminal.
  Google Drive uses Google's system installer and needs admin authorization.
- The cask backend stores receipts under /opt/homebrew
  without requiring the brew executable. AeroSpace uses its upstream ZIP.
  Update its pinned app version, URL, checksum and artifact together with
  the CLI version and bin_path in air-tools.toml.
- Install Rex, ChatGPT, Chrome, Tailscale, Claude Code and the licensed
  Berkeley Mono fonts separately. Keep authentication and font files out
  of Git. Neovim and tmux manage their own plugins.

Check with `mise -E air dot status` or `mise -E pro dot status`.
