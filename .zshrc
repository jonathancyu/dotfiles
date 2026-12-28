typeset -U path
path=("$HOME/.local/bin" "$HOME/.local/scripts" $path)
[[ -d /Applications/kitty.app/Contents/MacOS ]] && path+=(/Applications/kitty.app/Contents/MacOS)
export EDITOR=nvim
# Shims resolve per-project versions without running mise at shell startup.
path=("$HOME/.local/share/mise/shims" "$HOME/.atuin/bin" $path)
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_dups hist_ignore_space
plugins_dir="$HOME/.local/share/zsh/plugins"
fpath=("$plugins_dir/zsh-completions/src" "$HOME/.local/share/zsh/site-functions" $fpath)
autoload -Uz compinit
dumps=(~/.zcompdump(N.mh-24))
if (( $#dumps )); then
  [[ ~/.zcompdump.zwc -nt ~/.zcompdump ]] || zcompile ~/.zcompdump
  compinit -C -d ~/.zcompdump
else
  compinit -d ~/.zcompdump
fi
# Cache the large vi-mode script after installation or an update.
vi_mode="$plugins_dir/zsh-vi-mode/zsh-vi-mode.zsh"
if [[ -r $vi_mode && ( ! -f $vi_mode.zwc || $vi_mode -nt $vi_mode.zwc ) && -w ${vi_mode:h} ]]; then
  zcompile "$vi_mode"
fi
unset vi_mode

# mise bootstrap repos apply downloads the pinned plugins outside startup.
for plugin in zsh-titles/titles.plugin.zsh zsh-autosuggestions/zsh-autosuggestions.zsh \
              fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh zsh-vi-mode/zsh-vi-mode.plugin.zsh; do
  [[ -r "$plugins_dir/$plugin" ]] && source "$plugins_dir/$plugin"
done
unset plugin plugins_dir dumps

# Refresh generated shell hooks only when the executable changes.
_personal_hook() {
  (( $+commands[$1] )) || return 0
  local file="$HOME/.cache/zsh/$1.zsh"
  if [[ ! -s $file || ${commands[$1]} -nt $file || ~/.config/mise/config.toml -nt $file ]]; then
    mkdir -p "$HOME/.cache/zsh"
    command "$@" > "$file.$$" && mv "$file.$$" "$file" || { rm -f "$file.$$"; return 1; }
  fi
  source "$file"
}
[[ $TERM == dumb ]] || _personal_hook starship init zsh
zvm_after_init_commands+=('_personal_hook atuin init zsh --disable-up-arrow')
[[ "$TERM" == xterm-kitty ]] && alias ssh="kitty +kitten ssh"
alias l='ls -alG'
alias ..='cd ..' ...='cd ../..' ....='cd ../../..' .....='cd ../../../..'
alias python=python3 pr='gh pr checkout'
# tmux
alias ts="tmux-sessionizer"
alias ta="tmux attach"
alias tcs="tmux-clean-sessions.sh"

# miscellaneous
alias nv='source .venv/bin/activate'
# Zoxide (lazy loaded)
_zoxide_init() {
  unfunction z 2>/dev/null
  eval "$(zoxide init --cmd z zsh)"
}
z() { _zoxide_init; z "$@" }

# Lazygit
alias lg=lazygit
# Pnpm
alias p='pnpm'
alias pi='pnpm i'
alias pd='pnpm run dev'
alias pt='pnpm run test'

# Neovim
alias vim=nvim
alias vi=nvim
alias v=nvim
alias vimdiff='nvim -d'
alias vd=vimdiff
alias vt='nvim -c "set noswapfile | set buftype=nofile | set nomodified"'
alias vj='nvim -c "set noswapfile | set buftype=nofile | set filetype=json | set nomodified"'
d() {
  nvim +"CodeDiff $1"
}
# Yazi
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}
