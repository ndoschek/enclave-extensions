# omz-custom

Copied into `~/.oh-my-zsh/custom` (`$ZSH_CUSTOM`) at image build time.

- `*.zsh` in this folder: sourced by oh-my-zsh after plugins load.
- `themes/<name>.zsh-theme`: custom themes, used via `ZSH_THEME_NAME`.
- `plugins/<name>/<name>.plugin.zsh`: custom plugins, enabled via
  `OMZ_PLUGINS` in `settings.sh`.

To bring your host config, copy your own `~/.oh-my-zsh/custom` content here.
