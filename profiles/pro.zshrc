# Workstation-only paths. The shared shell puts mise shims first.
path=(/usr/local/bin /opt/homebrew/bin /opt/homebrew/sbin $path)
fpath+=(/opt/homebrew/share/zsh/site-functions)
export PNPM_HOME="$HOME/Library/pnpm"
path+=("$PNPM_HOME" "$HOME/.bun/bin" "$HOME/.local/share/vite-plus/bin" /opt/homebrew/opt/postgresql@16/bin)
desktop="/Applications/Docker.app/Contents/Resources/bin"
[[ -x "$desktop/docker" ]] && path=("$desktop" $path)
unset desktop
source "$HOME/dotfiles/.zshrc"
alias t3='open -a "T3 Code (Nightly)"'
[[ ! -r "$HOME/.daytona.completion_script.zsh" ]] || source "$HOME/.daytona.completion_script.zsh"
[[ ! -r "$HOME/.config/dotfiles/pro.local.zsh" ]] || source "$HOME/.config/dotfiles/pro.local.zsh"
