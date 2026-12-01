#!/bin/bash
# Copyright (C) 2026 EclipseSource GmbH and others.
#
# This program and the accompanying materials are made available under the
# terms of the MIT License, which is available in the project root.
#
# SPDX-License-Identifier: MIT

# Install oh-my-zsh and configure zsh with the settings shipped next to this
# script (settings.sh, zshrc.pre, zshrc.local, omz-custom/).
set -euo pipefail

feature_dir="$(cd "$(dirname "$0")" && pwd)"

ZSH_THEME_NAME="robbyrussell"
OMZ_PLUGINS="git"
OMZ_EXTERNAL_PLUGINS=""
# shellcheck source=/dev/null
[ -f "$feature_dir/settings.sh" ] && . "$feature_dir/settings.sh"

# Install oh-my-zsh if not present
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    sh -c "$(wget -O- https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# Theme and plugins must be set before oh-my-zsh.sh is sourced, so edit the
# lines the oh-my-zsh template already has.
if [ -f ~/.zshrc ]; then
    # "|" as delimiter: theme names like powerlevel10k/powerlevel10k have "/".
    sed -i "s|^ZSH_THEME=.*|ZSH_THEME=\"${ZSH_THEME_NAME}\"|" ~/.zshrc
    sed -i "s|^plugins=(.*)|plugins=(${OMZ_PLUGINS})|" ~/.zshrc
else
    printf 'ZSH_THEME="%s"\n' "$ZSH_THEME_NAME" > ~/.zshrc
fi

zsh_custom="$HOME/.oh-my-zsh/custom"

# Your $ZSH_CUSTOM content: *.zsh files, themes/, plugins/
if [ -d "$feature_dir/omz-custom" ]; then
    mkdir -p "$zsh_custom"
    cp -R "$feature_dir/omz-custom/." "$zsh_custom/"
fi

# Third-party plugins and themes, cloned into $ZSH_CUSTOM. An entry may pin a
# tag or commit as URL#REF; without it the default branch's latest commit is used.
for entry in $OMZ_EXTERNAL_PLUGINS; do
    url="${entry%%#*}"
    ref=""
    [ "$url" != "$entry" ] && ref="${entry#*#}"
    name="$(basename "$url" .git)"
    case "$name" in
        *-theme|powerlevel10k) dest="$zsh_custom/themes/$name" ;;
        *) dest="$zsh_custom/plugins/$name" ;;
    esac
    [ -d "$dest" ] && continue
    if [ -n "$ref" ]; then
        git init -q "$dest"
        git -C "$dest" fetch -q --depth 1 -- "$url" "$ref"
        git -C "$dest" checkout -q FETCH_HEAD
    else
        git clone -q --depth 1 -- "$url" "$dest"
    fi
done

# Settings that oh-my-zsh reads while loading go right before it is sourced.
if [ -f "$feature_dir/zshrc.pre" ]; then
    pre="$(mktemp)"
    printf '# --- ide-zsh-omz: zshrc.pre ---\n' > "$pre"
    cat "$feature_dir/zshrc.pre" >> "$pre"
    printf '# --- end zshrc.pre ---\n' >> "$pre"
    # shellcheck disable=SC2016 # literal $ZSH
    if grep -q '^source \$ZSH/oh-my-zsh.sh' ~/.zshrc; then
        awk -v pre="$pre" '/^source \$ZSH\/oh-my-zsh.sh/ { while ((getline line < pre) > 0) print line } { print }' \
            ~/.zshrc > ~/.zshrc.tmp && mv ~/.zshrc.tmp ~/.zshrc
    else
        cat "$pre" ~/.zshrc > ~/.zshrc.tmp && mv ~/.zshrc.tmp ~/.zshrc
    fi
    rm -f "$pre"
fi

# PATH and nvm
cat >> ~/.zshrc <<'ZSHRC'

export PATH="$HOME/.local/bin:$PATH"
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
ZSHRC

# Terminal size handling for better TTY support
cat >> ~/.zshrc <<'ZSHRC'

if [[ -n "$PS1" ]] && command -v stty >/dev/null; then
  function _update_size {
    local rows cols
    { stty size } 2>/dev/null | read rows cols
    ((rows)) && export LINES=$rows COLUMNS=$cols
  }
  TRAPWINCH() { _update_size }
  _update_size
fi
ZSHRC

# Personal config last, so it can override everything above
if [ -f "$feature_dir/zshrc.local" ]; then
    printf '\n# --- ide-zsh-omz: zshrc.local ---\n' >> ~/.zshrc
    cat "$feature_dir/zshrc.local" >> ~/.zshrc
fi

echo "ide-zsh-omz installed"
