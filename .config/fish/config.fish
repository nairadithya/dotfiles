# User binaries: uv/Antigravity (~/.local/bin), bun, personal scripts.
# fish_add_path skips duplicates and directories that don't exist.
fish_add_path --global --move ~/.local/bin ~/.bun/bin ~/bin

status is-interactive; or return

set -g fish_greeting
starship init fish | source

# Aliases
alias xo='xdg-open'
alias ls='ls --color'

# Emacs aliases
set emacs_alias 'emacsclient -t'
alias ec=$emacs_alias
alias nvim=$emacs_alias
alias vim=$emacs_alias
alias vi=$emacs_alias

alias ppt2pdf='libreoffice --headless --convert-to pdf'
