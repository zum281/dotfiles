###################
### COMPLETIONS ###
###################

# Load completions
zmodload zsh/complist
autoload -U compinit && compinit
zinit cdreplay -q
_comp_options+=(globdots) # include hidden files

##########################
### Completion styling ###
##########################

# case insensitive completions
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# enable colors for completions
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# arrow-key menu selection
zstyle ':completion:*' menu select

# group matches by type, with headers
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

# descriptions next to options/commands
zstyle ':completion:*' verbose yes

# no "show all N possibilities" prompts
zstyle ':completion:*' list-prompt ''
zstyle ':completion:*' select-prompt ''


# shift-tab goes back in the menu
bindkey -M menuselect '^[[Z' reverse-menu-complete

# cache slow completions
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$HOME/.cache/zsh/zcompcache"

# git switch/checkout: complete local branches only, no remote
export GIT_COMPLETION_CHECKOUT_NO_GUESS=1
