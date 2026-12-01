# Nushell — a session shell for Ghostty and Herdr. zsh stays the system
# shell ($SHELL), so scripts and tools that expect it are not affected.
#
# Aliases live in aliases.nu, next to this file.

$env.config.show_banner = false
$env.config.buffer_editor = ["zed" "--wait"]   # used by `config nu` and Ctrl+O

# --- Environment ------------------------------------------------------------
# ~/.zprofile is the single source for PATH and exported variables. Nushell is
# started directly by the terminal, so nothing has read it yet: import the
# environment of a zsh login shell once. Shells started from zsh skip this.
if ($env.HOMEBREW_PREFIX? | is-empty) {
  let skip = [PWD OLDPWD SHLVL _ SHELL CURRENT_FILE FILE_PWD PROCESS_PATH]
  ^/bin/zsh -lc 'env -0'
  | split row (char nul)
  | parse --regex '(?s)^(?<name>[^=]+)=(?<value>.*)$'
  | where name not-in $skip
  | reduce --fold {} {|it, acc| $acc | upsert $it.name $it.value }
  | upsert PATH {|vars| $vars.PATH | split row (char esep) }
  | load-env
}

# Programs started from here (editors, agents, tmux) read $SHELL to pick a
# shell for their own subprocesses. Keep that zsh.
$env.SHELL = "/bin/zsh"

# --- Tool integrations --------------------------------------------------------
# Each tool prints its own init script. Nushell cannot `source` a file that
# does not exist yet, so the scripts are written to the autoload directory,
# which is read right after this file. Checked at every start so they never
# go stale after a tool upgrade.
let autoload = ($nu.data-dir | path join "vendor" "autoload")
mkdir $autoload

# Only touch a file when its content changed, so terminals opening at the
# same moment never read a half-written script.
def write-if-changed [name: string, content: string] {
  let file = ($nu.data-dir | path join "vendor" "autoload" $name)
  if not ($file | path exists) or (open --raw $file) != $content {
    $content | save --force $file
  }
}

write-if-changed "mise.nu" (^mise activate nu)
write-if-changed "atuin.nu" (^atuin init nu --disable-up-arrow)
write-if-changed "carapace.nu" (^carapace _carapace nushell)
write-if-changed "starship.nu" (^starship init nu)

source aliases.nu
