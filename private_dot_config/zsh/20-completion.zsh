# Completion — compinit must run before anything that registers completions
# (carapace in 30-tools.zsh, bun below).
fpath=("$HOME/.zsh/completions" $fpath)
autoload -U compinit && compinit

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
