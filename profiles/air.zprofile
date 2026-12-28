# Keep CLI tools available to login shells, including non-interactive ones.
typeset -U path
path=("$HOME/.local/bin" "$HOME/.local/share/mise/shims" $path)
