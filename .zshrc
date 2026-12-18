# Environment first: PATH (with Homebrew on macOS) and the Homebrew completion dir
# in fpath must be ready before the plugins, the completions and the aliases load
source "$HOME/.env"

# zgenom plugin manager
#   https://github.com/jandamm/zgenom
# prezto's completion module runs compinit, so zgenom must not run it too
ZGEN_AUTOLOAD_COMPINIT=0
source "${HOME}/.local/share/zgenom/zgenom.zsh"

# Check for plugin updates every 7 days.
# Not zgenom itself: it is a submodule on a detached HEAD, so its self-update
# (git pull) fails and tries again in each new shell. Update it yourself with:
#   git submodule update --remote .local/share/zgenom
# This does not increase the startup time.
zgenom autoupdate --no-background --plugin 7

# Autoreload if .zshrc has changed
ZGEN_RESET_ON_CHANGE=("${${:-$HOME/.zshrc}:A}" "${${:-$HOME/.alias}:A}" "${${:-$HOME/.env}:A}")

# Load zgenom
if ! zgenom saved; then
	# Set case-sensitivity for completion, history lookup, etc.
	zgenom prezto '*:*' case-sensitive 'no'

	# Color output (auto set to 'no' on dumb terminals)
	zgenom prezto '*:*' color 'yes'

	# Set the key mapping style to 'emacs' or 'vi'
	zgenom prezto editor key-bindings 'vi'

	# Do not auto convert .... to ../..
	zgenom prezto editor dot-expansion 'no'

	# Ignore submodules when they are 'dirty', 'untracked', 'all', or 'none'
	zgenom prezto git:status:ignore submodules 'all'

	# Auto set the tab and window titles
	zgenom prezto terminal auto-title 'yes'

	# Set the Prezto modules to load (the order matters)
	ZGEN_PREZTO_LOAD_DEFAULT=0
	zgenom prezto
	zgenom prezto archive
	zgenom prezto environment
	zgenom prezto terminal
	zgenom prezto editor
	zgenom prezto history
	zgenom prezto directory
	zgenom prezto completion
	zgenom prezto prompt
	zgenom prezto git
	zgenom prezto syntax-highlighting
	zgenom prezto history-substring-search

	# Other plugins
	[[ $OSTYPE == linux* ]] && zgenom load gentoo/gentoo-zsh-completions src
	zgenom load t413/zsh-background-notify
	zgenom load dvorszkid/zsh-prompt-cylon
	zgenom load zsh-users/zsh-completions

	# Custom theme
	zgenom prezto prompt theme 'cylon'

	# Save all to init script
	zgenom save

	# Compile your zsh files
	zgenom compile "$HOME/.zshrc"
fi


##
# Custom options
##
setopt nonomatch # pass the unevaluated argument like bash
setopt print_exit_value
unsetopt rm_star_silent
setopt inc_append_history       # Appends every command to the history file once it is executed
unsetopt share_history          # Does NOT reload the history whenever you use it
#setopt glob_dots                # include dotfiles in globbing
unsetopt list_beep              # no bell on ambiguous completion
unsetopt hist_beep              # no bell on error in history
unsetopt beep                   # no bell on error


##
# Custom keys
##

# History search
bindkey "$key_info[PageUp]" history-substring-search-up
bindkey "$key_info[PageDown]" history-substring-search-down

# Open man page for current command
bindkey "^Xm" run-help

# Do not execute, just add to history
bindkey "^Xp" push-line-or-edit

# Edit current command in vim
bindkey "^Xv" edit-command-line

# Custom widget to store a command line in history without executing it
commit-to-history() {
  print -s ${(z)BUFFER}
  zle send-break
}
zle -N commit-to-history
bindkey "^Xh" commit-to-history

# Control + arrows to navigate words
for key in "${(s: :)key_info[ControlLeft]}"
	bindkey -M viins "$key" backward-word
for key in "${(s: :)key_info[ControlRight]}"
	bindkey -M viins "$key" forward-word

# Alt + arrows to navigate words (Mac)
bindkey -M viins "^[[1;3D" backward-word
bindkey -M viins "^[[1;3C" forward-word


##
# Make Vi mode transitions faster (KEYTIMEOUT is in hundredths of a second)
##
KEYTIMEOUT=1


##
# Shared shell aliases
##
source "$HOME/.alias"


##
# FZF integration
##
if (( $+commands[fzf] ))
then
  HOMEBREW_INSTALL_PATH=${commands[fzf]:A:h:h} # resolves symlinks without subprocesses
  source_if_available "$HOMEBREW_INSTALL_PATH/shell/completion.zsh"
  source_if_available "$HOMEBREW_INSTALL_PATH/shell/key-bindings.zsh"
  source_if_available "/usr/share/fzf/key-bindings.zsh"
  source_if_available "/usr/share/zsh/site-functions/_fzf"
fi


##
# Get notified when someone logs in
##
watch=(notme)                   # watch all logins
logcheck=30                     # every 30 seconds
WATCHFMT="%n from %M has %a tty%l at %T %W"


##
# Local .zshrc
##
source_if_available "$HOME/.zshrc.local"


##
# Pre execution hook
##
# tmux keeps the environment of the session it was started in. After a Hyprland restart the
# panes would keep stale display/Hyprland variables (hyprctl would fail), so refresh them
# from tmux's session environment (updated on attach via `update-environment`).
function fix_display {
    [[ -n $TMUX ]] || return
    local line
    for line in ${(f)"$(tmux show-environment 2>/dev/null)"}; do
        case $line in
            DISPLAY=*|WAYLAND_DISPLAY=*|HYPRLAND_INSTANCE_SIGNATURE=*|XDG_CURRENT_DESKTOP=*) export "$line" ;;
            -DISPLAY|-WAYLAND_DISPLAY|-HYPRLAND_INSTANCE_SIGNATURE) unset "${line#-}" ;;
        esac
    done
}
add-zsh-hook preexec fix_display


##
# DirEnv: auto load '.envrc' project files
# (environment unset is for opening a new tab on tmux)
##
[[ -n $TMUX ]] && unset DIRENV_DIR DIRENV_DIFF DIRENV_FILE DIRENV_WATCHES
if command -v direnv &> /dev/null
then
    eval "$(direnv hook zsh)"
fi


##
# Zoxide zsh integration
##
if command -v zoxide &> /dev/null
then
    eval "$(zoxide init zsh)"
fi


##
# Automatic session name for git repos
##
function update_tmux_session
{
    # Runs on every prompt, so it starts few processes:
    # tmux and git (one more git for a detached HEAD, and tmux only on a change).
    emulate -L zsh
    local session head repo name

    session=$(tmux display-message -p '#S') || return
    [[ ${session%% *} == git ]] || return

    # Exit status: 0 on a branch, 1 on a detached HEAD, 128 outside a git repo
    head=$(git symbolic-ref --short -q HEAD 2>/dev/null)
    case $? in
        0) ;;
        1) head=$(git name-rev --tags --name-only --no-undefined HEAD 2>/dev/null) || return ;;
        *) return ;;
    esac
    [[ -n $head ]] || return

    # The first directory below .../git/ is the repo name
    [[ $PWD == */git/* ]] && repo=${${PWD#*/git/}%%/*}
    # tmux does not allow '.' in session names
    name="git - ${repo:+$repo }(${head//./-})"
    [[ $name == "$session" ]] || tmux rename-session -t "$session" "$name"
}

if [ -z "$MC_SID" ] && [ -n "$TMUX" ]; then
    add-zsh-hook precmd update_tmux_session
fi


##
# Auto start default tmux session on ssh
##
if [[ -z "$TMUX" ]] && [ "$SSH_CONNECTION" != "" ]; then
    tmuxs dropdown
fi
