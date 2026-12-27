# ▒███████▒  ██████  ██░ ██  ██▀███   ▄████
# ▒ ▒ ▒ ▄▀░▒██    ▒ ▓██░ ██▒▓██ ▒ ██▒▒██▀ ▀█
# ░ ▒ ▄▀▒░ ░ ▓██▄   ▒██▀▀██░▓██ ░▄█ ▒▒▓█    ▄
#   ▄▀▒   ░  ▒   ██▒░▓█ ░██ ▒██▀▀█▄  ▒▓▓▄ ▄██▒
# ▒███████▒▒██████▒▒░▓█▒░██▓░██▓ ▒██▒▒ ▓███▀ ░
# ░▒▒ ▓░▒░▒▒ ▒▓▒ ▒ ░ ▒ ░░▒░▒░ ▒▓ ░▒▓░░ ░▒ ▒  ░
# ░░▒ ▒ ░ ▒░ ░▒  ░ ░ ▒ ░▒░ ░  ░▒ ░ ▒░  ░  ▒
# ░ ░ ░ ░ ░░  ░  ░   ░  ░░ ░  ░░   ░ ░
#   ░ ░          ░   ░  ░  ░   ░     ░ ░
# ░                                  ░

# Set locale ###############################################
export LC_ALL=en_US.UTF-8
############################################################

# Set editor ###############################################
export EDITOR=nvim
############################################################

# Path for homebrew ########################################
BREW_PREFIX="/opt/homebrew"
if [[ $CPUTYPE == "x86_64" ]]; then
    BREW_PREFIX="/usr/local"
fi

export PATH=$BREW_PREFIX/bin:$PATH
export PATH=$BREW_PREFIX/sbin:$PATH

export PATH=$PATH:$BREW_PREFIX/opt/llvm/bin
export PATH=$PATH:$HOME/.local/bin
############################################################

# Use beam shape cursor on startup.
echo -ne '\e[5 q'

# Use beam shape cursor for each new prompt.
_fix_cursor() {
   echo -ne '\e[5 q'
}

precmd_functions+=(_fix_cursor)

# Instant prompt
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# List directories when directory is changed
chpwd() {
    [[ -t 1 ]] || return 0
    eza -a --icons always .
}

# Plugins ####################################################
ZSH_DISABLE_COMPFIX=true
DISABLE_AUTO_UPDATE=true

# Must be set before plugins load: skip autopair's init at source time and its bindkey forks
AUTOPAIR_INHIBIT_INIT=1
AUTOPAIR_SPC_WIDGET=magic-space
AUTOPAIR_BKSPC_WIDGET=backward-delete-char
AUTOPAIR_DELWORD_WIDGET=backward-kill-word

compinit() { unfunction compinit; autoload -Uz compinit; compinit -C "$@" }

source "${HOME}/.zgenom/zgenom.zsh"

if ! zgenom saved; then
    zgenom ohmyzsh

    fpath=($BREW_PREFIX/share/zsh/site-functions $fpath)
    zgenom ohmyzsh plugins/brew
    zgenom ohmyzsh plugins/colored-man-pages
    zgenom ohmyzsh plugins/docker
    zgenom ohmyzsh plugins/extract
    zgenom ohmyzsh plugins/macos

    zgenom load z-shell/F-Sy-H F-Sy-H.plugin.zsh
    zgenom load hlissner/zsh-autopair autopair.plugin.zsh
    zgenom load romkatv/zsh-defer
    zgenom load zsh-users/zsh-autosuggestions
    zgenom load jeffreytse/zsh-vi-mode
    zgenom load zsh-users/zsh-history-substring-search
    zgenom load zsh-users/zsh-completions

    zgenom load romkatv/powerlevel10k powerlevel10k

    # zgenom-compile's glob needs extendedglob; without it the compile step silently does nothing
    () { setopt localoptions extendedglob; zgenom save }
fi

[[ -r $BREW_PREFIX/share/autojump/autojump.zsh ]] && source $BREW_PREFIX/share/autojump/autojump.zsh
autopair-init  # emacs-keymap bindings; zsh-vi-mode re-runs it for the vi keymaps
##############################################################

## Syntax highlighting theme #################################
[[ $_fsh_theme_name == catppuccin-mocha ]] || (( ! $+functions[fsh_theme] )) || fsh_theme -q CONFIG:catppuccin-mocha
##############################################################

# Powerlevel10k configs ######################################
source $HOME/.p10k.zsh
#############################################################

## Autosuggestions config ##################################
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
ZSH_AUTOSUGGEST_USE_ASYNC=true
# Wrap widgets once instead of on every prompt; re-wrap once at the 2nd prompt
# (p10k wraps its widgets during the 1st) and after zvm's lazy keybindings
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
_asug_rebind() { (( _asug_n++ )) || return 0; _zsh_autosuggest_bind_widgets; add-zsh-hook -d precmd _asug_rebind; unset _asug_n }
add-zsh-hook precmd _asug_rebind
zvm_after_lazy_keybindings_commands+=(_zsh_autosuggest_bind_widgets)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#585b70"
# Disables lag
zstyle ':bracketed-paste-magic' active-widgets '.self-*'
############################################################

## Autopair config #########################################
zvm_after_init_commands=(autopair-init)
############################################################

## Vi mode config ##########################################
ZVM_INIT_MODE=sourcing
ZVM_READKEY_ENGINE=zle
ZVM_VI_HIGHLIGHT_BACKGROUND=#585b70
ZVM_VI_HIGHLIGHT_FOREGROUND=#b4befe
ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
############################################################

## Vi-Mode ZSH #############################################
# Better searching in command mode
bindkey -M vicmd '?' history-incremental-search-backward
bindkey -M vicmd '/' history-incremental-search-forward
############################################################

## ZSH substring search ####################################
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=true
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND="bg=0,fg=green,underline"
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND=""

bindkey -M vicmd "k" history-substring-search-up
bindkey -M vicmd "j" history-substring-search-down

zvm_after_init() {
    bindkey '^[OA' history-substring-search-up
    bindkey '^[OB' history-substring-search-down
}
############################################################

## Fix git autocomplete commits ############################
[ -e /opt/homebrew/share/zsh/site-functions/_git ] && \
    rm /opt/homebrew/share/zsh/site-functions/_git
############################################################

## Additional stuff ########################################
source $HOME/.zsh_profile
############################################################

## Eza colours #############################################
source $HOME/.config/eza/colours.zsh
############################################################

# vim: ft=bash
