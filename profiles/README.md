# Mac dotfiles

Use Git, Zsh and a recent mise with `mise bootstrap repos` and `mise dot`.
Clone into ~/dotfiles. Install the GUI apps and shell tools separately.
Review the checkout before trusting it.

```sh
cd ~/dotfiles
git submodule update --init .tmux/plugins/tpm .config/kitty/catppuccin-kitty
mise trust
mise -E air bootstrap --dry-run
mise -E air bootstrap
```

Use `-E pro` instead on the work Mac. Back up conflicting files before
applying. The profiles are additive. If repurposing a Pro, unlink
~/.config/dotfiles/work.zsh before using the personal profile.

The shared .zshrc uses mise shims and five pinned plugin checkouts.
Run `mise bootstrap repos apply` to restore the plugins independently.
The Air profile links Rex. The Pro links Kitty and the work shell additions,
including Vite+ when installed, the t3 alias and AWS helpers. The work
link also enables tmux Alt-A and changes AeroSpace Ctrl-Shift-C to ChatGPT.
The open-terminal and open-ai scripts select apps by hardware model.

To reproduce the Air's global Node and CLI versions on a new machine,
run these once. Existing project pins take precedence.

```sh
mise use -g node@26.15.1
MISE_NPM_PACKAGE_MANAGER=npm MISE_NPM_SHELL_OUT=true mise use -g npm:pnpm@12.30.1 npm:@openai/codex@0.180.0
```

Check with `mise -E air dot status` or `mise -E pro dot status`.
