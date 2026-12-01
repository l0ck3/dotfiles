# Dotfiles

Chezmoi-managed dotfiles for macOS development environment.

## Structure

Chezmoi uses a naming convention to map source files to their destinations:

- `dot_` prefix → `.` (e.g., `dot_zshrc` → `~/.zshrc`)
- `private_` prefix → restricted permissions (600 for files, 700 for directories)
- `.tmpl` suffix → rendered as a template with the machine data (see below)
- Directory structure mirrors your home directory

The source directory is wherever this repo is cloned; `chezmoi source-path` prints it and `chezmoi cd` takes you there.

## What's Managed

- **`.zprofile`, `.zshrc`, `.config/zsh/`** - Shell configuration with mise, fzf, atuin, carapace, starship (see [Shell Layout](#shell-layout))
- **`Library/Application Support/nushell/`** - Nushell, the session shell in Ghostty and Herdr (see [Nushell](#nushell))
- **`.config/git/config`** - Git configuration with the delta diff viewer (email per machine)
- **`.config/starship.toml`** - Starship prompt theme
- **`.config/ghostty/config`** - Ghostty terminal emulator
- **`.config/zed/`** - Zed settings and keymap (SSH hosts come from a local, unmanaged file)
- **`.config/mise/`** - Global mise tools (`config.toml` shared, `conf.d/<machine>.toml` per machine)
- **`.config/atuin/`, `.config/btop/`, `.config/gh/config.yml`, `.config/herdr/config.toml`** - Tool settings
- **`.config/karabiner/karabiner.json`** - Caps Lock → Hyper key
- **`.config/1Password/ssh/agent.toml`** - 1Password SSH agent (keys from the Private vault)

Not managed on purpose: credentials and tokens (`gh/hosts.yml`, `op/`, API keys), app state, and `.bashrc` / `.profile` (installers write into them).

## Day-to-Day Workflow

The rule: **change the source, then apply**. `$HOME` is the output. The prompt shows `⚑ dotfiles` whenever `$HOME` and the source disagree.

`chezmoi edit`, `add` and `re-add` commit to this repo automatically (`autoCommit`). Nothing is pushed until you push.

### I want to change a config

```bash
dot ~/.config/ghostty/config   # alias for: chezmoi edit --apply
```

It opens the source file in Zed, and applies and commits when you close the tab. This also works for templates. For shell changes, run `reload!` afterwards (apply, then re-source the shell files).

### An app changed its own config

The `⚑ dotfiles` flag appears. Look first, then pick a direction:

```bash
chezmoi diff                    # what `chezmoi apply` would change in $HOME
chezmoi re-add                  # keep the app's version: copy it into the source
chezmoi apply ~/.config/foo     # discard the app's version: restore from the source
```

`re-add` skips templates (`git/config`, `zed/settings.json`). Zed rewrites its own settings file, so this one comes back often. Copy the lines you want from the diff into the template:

```bash
chezmoi diff ~/.config/zed/settings.json
dot ~/.config/zed/settings.json
```

`chezmoi merge <file>` does the same as a three-way merge, but opens `vimdiff` unless `merge.command` is set.

### I want to track a new file

```bash
chezmoi add ~/.config/foo/config.toml
```

Check it for tokens first: this repo is public.

### I installed a package

`brew install` does not record anything. Add the line to `Brewfile` (every machine) or `Brewfile.<machine>` (this machine type only), and commit.

From then on every machine installs it by itself: `chezmoi apply` and `chezmoi update` run `brew-bundle.sh` whenever a Brewfile has changed, and `mise install` whenever the mise tool lists have changed. Homebrew packages are never upgraded or removed automatically. mise also deletes tool versions that no config file needs any more (`mise prune`), so removing a tool from the lists removes it from the machine unless a project still asks for it. To check by hand:

```bash
./brew-bundle.sh check     # everything listed is installed
./brew-bundle.sh cleanup   # dry run: lists what is installed but not listed
```

For mise, `mise use -g <tool>` writes to the rendered `~/.config/mise/config.toml`, so follow it with `chezmoi re-add`.

### I edited the source repo directly

Editing files in the source directory (in Zed, or with an agent) skips `autoCommit`:

```bash
chezmoi diff      # preview
chezmoi apply
git add -A && git commit -m "..."
```

### Sync with other machines

```bash
chezmoi git -- log --oneline origin/main..   # what is not pushed yet
chezmoi git push
chezmoi update                               # on the other machine: pull and apply
```

Pulling uses HTTPS and needs no key, because the repo is public. Pushing uses SSH, so it needs a machine whose 1Password SSH agent holds a key registered on GitHub.

## Shell Layout

| File | Read by | Holds |
| --- | --- | --- |
| `~/.zprofile` | login shells, once per terminal session | `PATH`, exported variables (`EDITOR`, `SSH_AUTH_SOCK`), Homebrew |
| `~/.config/zsh/env/<machine>.zsh` | sourced by `~/.zprofile` | environment for this machine type only (`personal` or `work`) |
| `~/.zshrc` | interactive shells | only a loader for the files below |
| `~/.config/zsh/10-history.zsh` | | history size and options |
| `~/.config/zsh/20-completion.zsh` | | `compinit`, extra completions |
| `~/.config/zsh/30-tools.zsh` | | mise, fzf, atuin, carapace, starship |
| `~/.config/zsh/40-aliases.zsh` | | aliases |
| `~/.zshrc.local` | last, if it exists | this machine only; not managed |

The fragments load in name order, and `compinit` must run before the tools that register completions. To add a topic, create `NN-topic.zsh` in `private_dot_config/zsh/`; the loader picks it up.

When an installer appends a line to `~/.zshrc`, move it to `~/.zshrc.local` (or into a fragment if every machine needs it), then run `chezmoi apply ~/.zshrc`.

### Per-machine shell config

Shared settings stay in `~/.zprofile` and the numbered fragments. Anything for one machine type goes in a file named after it; `.chezmoiignore` installs only the file matching this machine:

| What | Source file |
| --- | --- |
| Environment variables, `PATH` | `private_dot_config/zsh/env/personal.zsh`, `env/work.zsh` |
| Aliases, functions, tool setup | `private_dot_config/zsh/NN-personal.zsh`, `NN-work.zsh` (for example `50-work.zsh`) |

These are plain files, not templates, so `chezmoi re-add` works on them. Use `~/.zshrc.local` instead for something that belongs to one single machine and should stay out of the repo.

## Nushell

Nushell is the shell you type in, inside Ghostty and Herdr. zsh is still the system shell: `$SHELL` is `/bin/zsh`, so scripts, editors and agents keep using it.

| Where | Setting |
| --- | --- |
| Ghostty | `command = /opt/homebrew/bin/nu` in `~/.config/ghostty/config` |
| Herdr app | `shell` in `~/.config/herdr-core/config.toml` |
| `herdr` CLI | `terminal.default_shell` in `~/.config/herdr/config.toml` |

Remove a line to get zsh back in that app.

The prompt is the same in both shells, and `$SHELL` says zsh in both. Nushell shows a cyan `nu` in front of the prompt.

The config is in `~/Library/Application Support/nushell/` (the macOS default location):

- `config.nu` - environment and tool integrations (mise, atuin, carapace, starship)
- `aliases.nu` - aliases; keep it in step with `~/.config/zsh/40-aliases.zsh`

Environment variables and `PATH` are not repeated there. `config.nu` imports them from a zsh login shell, so `~/.zprofile` and `~/.config/zsh/env/<machine>.zsh` stay the only place to set them. After changing one, run `reload!`: it applies the dotfiles and restarts Nushell in place, in the same window and directory. Herdr panes inherit the environment of the Herdr server, so there the change shows up after the server restarts (`herdr server stop`, then start Herdr again).

## Tool Stack

- **Homebrew** - Package manager for CLI tools
- **mise** - Runtime version manager (node, go, bun, elixir, python)
- **Chezmoi** - Dotfile management

## Fresh Install

One command sets up a new Mac from nothing:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/l0ck3/dotfiles/main/setup.sh)"
```

It installs Homebrew and chezmoi, asks whether the machine is `personal` or `work` and which git email to use, applies the dotfiles, then installs the Homebrew packages for that machine type, the mise runtimes and Claude Code. It is safe to run again.

Two things are left to do by hand: sign in to 1Password and enable its SSH agent (Settings > Developer), and recreate `~/.config/zed/ssh_connections.json` if you want Zed's SSH connections there (see [Private Data](#private-data)).

Optionally, apply the macOS preferences:

```bash
bash "$(chezmoi source-path)/macos-defaults.sh"
```

## Personal and Work Machines

Each machine is either `personal` or `work`. `chezmoi init` asks once for the machine type and the git email, and saves them as `machine` and `email` in `~/.config/chezmoi/chezmoi.toml` (generated from `.chezmoi.toml.tmpl`). Check it with:

```bash
chezmoi execute-template '{{ .machine }}'
```

Packages and tools are split into a shared file plus one file per machine type:

| What | Shared | Per machine |
| --- | --- | --- |
| Homebrew | `Brewfile` | `Brewfile.personal`, `Brewfile.work` |
| mise | `~/.config/mise/config.toml` | `~/.config/mise/conf.d/personal.toml`, `conf.d/work.toml` |
| Shell | `~/.zprofile`, `~/.config/zsh/NN-*.zsh` | `~/.config/zsh/env/<machine>.zsh`, `~/.config/zsh/NN-<machine>.zsh` |

Some configs are templates (`.tmpl`) instead: `~/.config/git/config` uses `{{ .email }}`. Edit them with `chezmoi edit` so the template is changed, not the rendered file.

## Private Data

This repo is public. Host names, user names on other machines and project paths must not be committed.

Commits to this repo always use the GitHub noreply address, set by a script at apply time and only for this repo. The email you give `chezmoi init` (a work address, for example) applies to every other repo on the machine.

Zed's SSH connections are the one case so far. They live in `~/.config/zed/ssh_connections.json`, a local file that chezmoi does not manage; the settings template reads it at apply time and leaves the key out when the file is missing. On a new machine, create that file by hand (a JSON array, the value of Zed's `ssh_connections` setting).

Only the mise file matching the machine type is installed (see `.chezmoiignore`). `mise use -g` writes to the shared `config.toml`, so move a tool into the per-machine file by hand if it should not be everywhere.

## Homebrew Bundle

`brew-bundle.sh` runs `brew bundle` on `Brewfile` plus this machine's `Brewfile.<machine>`:

```bash
./brew-bundle.sh                  # Install everything for this machine
./brew-bundle.sh check            # Verify all items installed
./brew-bundle.sh cleanup          # See what would be removed (dry run)
./brew-bundle.sh cleanup --force  # Remove packages not in either file
```

Use the script rather than plain `brew bundle`: `cleanup` against a single file would remove everything listed only in the other.

## Related Files

These files are part of the setup but not managed by chezmoi:

- `macos-defaults.sh` - macOS system preferences script (run it from the source directory)
