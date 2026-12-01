# ide-zsh-omz

zsh with oh-my-zsh as the shell of IDE integrated terminals, with your own
theme, plugins, and zsh config. Opt-in (disabled by default).

It extends [shell-extras](../shell-extras): the same packages and `~/.zshrc`
setup, plus it sets `SHELL` so IDE terminals open zsh, and it reads your
settings from files shipped with the feature.

**Priority**: 95

## Setup

Install from a fork branch, then enable it per session or in the global config
(`~/.config/enclave/config.json`):

```bash
enclave features add <owner>/enclave-extensions --ref <branch> --name ide-zsh-omz
enclave --features +ide-zsh-omz
```

```json
{ "features": ["+ide-zsh-omz"] }
```

Enable it instead of `shell-extras`, not next to it. If both are enabled, this
feature's `SHELL` wins (higher priority), but both write `~/.zshrc`.

The shell is fixed when a container starts, so start a new session. In an IDE
terminal, `echo "$0 $SHELL"` prints `zsh /usr/bin/zsh`.

## Packages (apt)

- `zsh`
- `bash-completion`

## Customizing

Edit these files in the feature, commit, and run
`enclave features update ide-zsh-omz`. The next session rebuilds the
image. Edits to `~/.zshrc` inside a container are lost when it is recreated.

- `settings.sh`:
  - `ZSH_THEME_NAME`: the oh-my-zsh theme.
  - `OMZ_PLUGINS`: plugins to enable, space-separated.
  - `OMZ_EXTERNAL_PLUGINS`: git URLs of third-party plugins or themes (such
    as `zsh-autosuggestions` or `powerlevel10k`), cloned into `$ZSH_CUSTOM`
    at build time. Add a plugin's name to `OMZ_PLUGINS` too. Pin a tag or
    commit with `URL#REF`.
- `zshrc.pre`: inserted right before oh-my-zsh is loaded, for settings it
  reads at load time (`zstyle`, `CASE_SENSITIVE`, `HIST_STAMPS`). By default
  it turns off oh-my-zsh's self-update, since the image build already installs
  the current version.
- `omz-custom/`: copied into `~/.oh-my-zsh/custom` (`$ZSH_CUSTOM`). Put your
  `*.zsh` files, `themes/`, and `plugins/` here, for example a copy of your
  host's `~/.oh-my-zsh/custom`.
- `zshrc.local`: appended to the end of `~/.zshrc`, for aliases, functions,
  and options.

The terminal font is a host setting: install a font such as a Nerd Font on the
host and set `terminal.integrated.fontFamily` in the IDE preferences.

## Installation

The install script:

1. Installs oh-my-zsh from its current `master`
2. Sets the theme and plugins from `settings.sh`
3. Copies `omz-custom/` and clones `OMZ_EXTERNAL_PLUGINS` into `$ZSH_CUSTOM`
4. Inserts `zshrc.pre` before oh-my-zsh is loaded
5. Adds PATH, nvm, and terminal size handling to `~/.zshrc`
6. Appends `zshrc.local`

Enclave's base image adds the direnv hook for zsh once `~/.zshrc` exists.

## Shell selection

`SHELL=/usr/bin/zsh` is set for the whole container, so anything that reads
it runs zsh, not only IDE terminals. For example, Claude Code's Bash tool runs
commands in `$SHELL`. A `SHELL` set by the tool's own spec wins over this
feature. `enclave shell` and `enclave exec` always start bash; run `zsh` there.

## Security

- Everything runs inside the container, at image build time as the session
  user. Nothing runs on the host.
- oh-my-zsh comes from its current `master` (as in `shell-extras`), and
  `OMZ_EXTERNAL_PLUGINS` entries without `#REF` from their latest commit. Their
  code runs in every zsh in the container, including agents' shells, so pin
  third-party plugins to a tag or commit.
- The feature's files are in your fork. On a public fork they are public, so
  keep tokens and other secrets out of `zshrc.pre`, `zshrc.local`, and
  `omz-custom/`.
