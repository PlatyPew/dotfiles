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

# Instant prompt
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# List directories when directory is changed
chpwd() {
    [[ -t 1 ]] || return 0
    eza -a --icons always .
}

## Eza colours #############################################
# Before the plugins: ohmyzsh copies LS_COLORS into the completion menu at load
source $HOME/.config/eza/colours.zsh
############################################################

# Plugins ####################################################
ZSH_DISABLE_COMPFIX=true
DISABLE_AUTO_UPDATE=true
# Read by ohmyzsh at load: dots while a completion computes, and - matches _
COMPLETION_WAITING_DOTS=true
HYPHEN_INSENSITIVE=true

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
##############################################################

## Syntax highlighting theme #################################
[[ $_fsh_theme_name == catppuccin-mocha ]] || (( ! $+functions[fsh_theme] )) || fsh_theme -q CONFIG:catppuccin-mocha
##############################################################

# Powerlevel10k configs ######################################
source $HOME/.p10k.zsh
#############################################################

## Autosuggestions config ##################################
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=200
# Fall back to what Tab would complete when history has no match
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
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

## Completion menu ########################################
# Labelled groups and a visible "no matches" message
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{#cba6f7}%B-- %d --%b%f'
zstyle ':completion:*:messages' format '%F{#f9e2af}%d%f'
zstyle ':completion:*:warnings' format '%F{#f38ba8}no matches: %d%f'
############################################################

## Autopair config #########################################
# Runs once zsh-vi-mode has set up its keymaps (init is inhibited at load above)
zvm_after_init_commands=(autopair-init)
############################################################

## Vi mode config ##########################################
ZVM_READKEY_ENGINE=zle
# The zle engine waits this long after Esc before entering normal mode (default 0.4)
ZVM_KEYTIMEOUT=0.15
ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BEAM
# Yanks, deletes and changes also go to the macOS clipboard
ZVM_SYSTEM_CLIPBOARD_ENABLED=true
ZVM_VI_HIGHLIGHT_YANK_DURATION=0.2
# argument: cia/daa text objects; split: gS splits or joins a pipeline
ZVM_PACKS=(argument split)
ZVM_VI_HIGHLIGHT_BACKGROUND=#585b70
ZVM_VI_HIGHLIGHT_FOREGROUND=#b4befe
ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
# Pasted text and incremental-search matches (zsh-vi-mode manages region:)
zle_highlight+=(paste:bg=#45475a isearch:bg=#585b70,fg=#b4befe)
############################################################

## Vi-Mode ZSH #############################################
# Better searching in command mode
bindkey -M vicmd '?' history-incremental-search-backward
bindkey -M vicmd '/' history-incremental-search-forward
############################################################

## ZSH substring search ####################################
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=true
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND="bg=0,fg=green,underline"
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND="fg=#f38ba8,underline"
# Smart case: a capital letter in the query makes the search case-sensitive
HISTORY_SUBSTRING_SEARCH_GLOBBING_FLAGS=l

bindkey -M vicmd "k" history-substring-search-up
bindkey -M vicmd "j" history-substring-search-down

# Arrow keys in both vi modes, for both sequences a terminal may send,
# plus Ctrl-P / Ctrl-N in insert mode
zvm_after_init() {
    local keymap
    for keymap in viins vicmd; do
        bindkey -M $keymap '^[OA' history-substring-search-up
        bindkey -M $keymap '^[[A' history-substring-search-up
        bindkey -M $keymap '^[OB' history-substring-search-down
        bindkey -M $keymap '^[[B' history-substring-search-down
    done
    bindkey -M viins '^P' history-substring-search-up
    bindkey -M viins '^N' history-substring-search-down
}
############################################################

## Fix git autocomplete commits ############################
[ -e /opt/homebrew/share/zsh/site-functions/_git ] && \
    rm /opt/homebrew/share/zsh/site-functions/_git
############################################################

## Additional stuff ########################################
source $HOME/.zsh_profile
############################################################

# vim: ft=bash
