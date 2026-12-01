# Dotfiles (see the README in the chezmoi source directory)
alias dot="chezmoi edit --apply"
alias reload!="chezmoi apply && source ~/.zprofile && source ~/.zshrc"

# Git
alias gst="git status"

# Files
alias ls="eza"
alias ll="eza -l"
alias la="eza -la"

# Kubernetes
alias k="kubectl"
