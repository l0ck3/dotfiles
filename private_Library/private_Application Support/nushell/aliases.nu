# Aliases — keep in step with ~/.config/zsh/40-aliases.zsh.
# `ls` is not aliased to eza here: Nushell's own `ls` returns a table that
# the rest of the shell can filter and sort.

# Dotfiles
alias dot = chezmoi edit --apply

# Apply the dotfiles, then replace this shell with a fresh one in the same
# window. Dropping HOMEBREW_PREFIX makes config.nu import the environment
# from ~/.zprofile again.
def reload! [] {
  ^chezmoi apply
  hide-env --ignore-errors HOMEBREW_PREFIX
  exec $nu.current-exe
}

# Git
alias gst = git status

# Files
alias ll = eza -l
alias la = eza -la

# Kubernetes
alias k = kubectl
