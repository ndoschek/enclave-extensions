# Settings for ide-zsh-omz, read by install.sh at image build time.
# Edit, commit, then run `enclave features update ide-zsh-omz`.

# oh-my-zsh theme, see https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME_NAME="robbyrussell"

# oh-my-zsh plugins (bundled ones only), space-separated
OMZ_PLUGINS="git"

# Third-party plugins or themes, cloned into $ZSH_CUSTOM at build time.
# Space-separated git URLs. Add plugin names to OMZ_PLUGINS as well, e.g.
#   OMZ_EXTERNAL_PLUGINS="https://github.com/zsh-users/zsh-autosuggestions#v0.7.1"
#   OMZ_PLUGINS="git zsh-autosuggestions"
# Pin a tag or commit with URL#REF. Plugin code runs in every zsh in the
# container, including agents' shells, so pin what you don't fully trust.
# Themes are detected by a "-theme" suffix or the name powerlevel10k; set
# ZSH_THEME_NAME to "<name>/<theme>" as the theme's docs say.
OMZ_EXTERNAL_PLUGINS=""
