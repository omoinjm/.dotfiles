set fish_greeting ""

# TERM is left to the terminal / tmux (default-terminal); forcing it here
# breaks undercurl and true colour inside tmux.

# theme
set -g theme_color_scheme terminal-dark
set -g fish_prompt_pwd_dir_length 1
set -g theme_display_user yes
set -g theme_hide_hostname no
set -g theme_hostname always

# aliases
alias ls "ls -p -G"
alias la "ls -A"
alias ll "ls -l"
alias lla "ll -A"
alias g git
alias cls clear

command -qv nvim && alias vim nvim && alias vi nvim

# alias l='ls -F'
command -v lsd >/dev/null && alias ls='lsd --group-dirs first' && alias tree='lsd --tree'
command -v colorls >/dev/null && alias ls='colorls --sd --gs' && alias tree='colorls --tree'

set -gx EDITOR nvim

set -gx PATH bin $PATH
set -gx PATH ~/bin $PATH
set -gx PATH ~/.local/bin $PATH

# Terminal theme (local copy, so starting a shell needs no network;
# refresh with: oh-my-posh config export --config <theme-url> --output <file>)
command -q oh-my-posh
and oh-my-posh init fish --config ~/.config/oh-my-posh/bubblesextra.omp.json | source

switch (uname)
    case Darwin
        source (dirname (status --current-filename))/config-osx.fish
    case Linux
        source (dirname (status --current-filename))/config-linux.fish
    case '*'
        source (dirname (status --current-filename))/config-windows.fish
end

set LOCAL_CONFIG (dirname (status --current-filename))/config-local.fish
if test -f $LOCAL_CONFIG
    source $LOCAL_CONFIG
end

# opencode
fish_add_path "$HOME/.opencode/bin"

# bun
set --export BUN_INSTALL "$HOME/.local/share/bun"
set --export PATH $BUN_INSTALL/bin $PATH

if status is-interactive
    sys_cleanup_due
    nvm use 24

    # sheets-desk overlay: stream the command line to the Cheat Sheets app
    # source ~/dev/github/docs/cheat-sheets/app/shell/sheets.fish

    # keep last: daily machine-snapshot status (no-op on machines without the log)
    functions -q snapshot_status; and snapshot_status
end
