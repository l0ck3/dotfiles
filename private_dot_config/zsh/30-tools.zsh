# Tool integrations. Needs compinit (20-completion.zsh) to have run.

# mise — runtime versions (node, go, elixir, ...)
command -v mise >/dev/null && eval "$(mise activate zsh)"

source <(fzf --zsh)
eval "$(atuin init zsh --disable-up-arrow)"
source <(carapace _carapace)
eval "$(starship init zsh)"
