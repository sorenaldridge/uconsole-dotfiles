# ~/.bashrc - uConsole Configuration

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# ====== History Settings ======
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend

# ====== Shell Options ======
shopt -s checkwinsize
shopt -s globstar
shopt -s cdspell
shopt -s dirspell

# ====== Colors ======
# Gruvbox Dark color scheme for terminal
export TERM=xterm-256color

# LS_COLORS (Gruvbox)
export LS_COLORS='rs=0:di=01;34:ln=01;36:mh=00:pi=40;33:so=01;35:do=01;35:bd=40;33;01:cd=40;33;01:or=40;31;01:mi=00:su=37;41:sg=30;43:ca=30;41:tw=30;42:ow=34;42:st=37;44:ex=01;32'

# GCC colors
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# ====== PATH ======
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# ====== Prompt ======
# Simple Gruvbox prompt
PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '

# ====== Aliases ======

# Basic commands
alias ls='ls --color=auto'
alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# Safety nets
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'

# Modern replacements (if installed)
if command -v bat &> /dev/null; then
    alias cat='bat --style=plain'
    alias ccat='/bin/cat'
fi

if command -v exa &> /dev/null; then
    alias ls='exa --icons'
    alias ll='exa -lah --icons'
    alias tree='exa --tree --icons'
fi

if command -v rg &> /dev/null; then
    alias grep='rg'
fi

# System
alias update='sudo apt update && sudo apt upgrade'
alias ports='netstat -tulanp'
alias myip='curl ifconfig.me'

# Git shortcuts
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate'
alias gd='git diff'

# Tmux
alias ta='tmux attach -t'
alias tl='tmux list-sessions'
alias tn='tmux new -s'

# ====== SDR Aliases ======
alias sdr='sdrpp'
alias adsb='adsb-monitor'
alias ais='ais-monitor'
alias rtl-test='rtl_test -t'
alias rtl-scan='rtl_power -f 24M:1766M:1M -i 10 -g 50 scan.csv'
alias weather='weather-sat'

# Quick frequency presets
alias freq-adsb='sdrpp --freq 1090000000'
alias freq-noaa='sdrpp --freq 137100000'
alias freq-ais='sdrpp --freq 161975000'
alias freq-weather='sdrpp --freq 162400000'

# ====== Functions ======

# Create directory and cd into it
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Extract various archive types
extract() {
    if [ -f "$1" ]; then
        case "$1" in
            *.tar.bz2)   tar xjf "$1"     ;;
            *.tar.gz)    tar xzf "$1"     ;;
            *.bz2)       bunzip2 "$1"     ;;
            *.rar)       unrar x "$1"     ;;
            *.gz)        gunzip "$1"      ;;
            *.tar)       tar xf "$1"      ;;
            *.tbz2)      tar xjf "$1"     ;;
            *.tgz)       tar xzf "$1"     ;;
            *.zip)       unzip "$1"       ;;
            *.Z)         uncompress "$1"  ;;
            *.7z)        7z x "$1"        ;;
            *)           echo "'$1' cannot be extracted" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# Quick web search
google() {
    xdg-open "https://www.google.com/search?q=$*"
}

# Show weather
weather() {
    curl wttr.in/"${1:-Milwaukee}"
}

# Quick SDR frequency scanner
rtl-quick-scan() {
    echo "Scanning common frequencies..."
    echo "This may take a minute..."
    rtl_power -f 88M:108M:100k -i 1 -g 40 fm_scan.csv
    echo "Results saved to fm_scan.csv"
}

# Show PPM calibration
rtl-ppm() {
    echo "Calibrating RTL-SDR PPM offset..."
    echo "Make sure you're near a GSM tower"
    kal -s GSM900
}

# ====== FZF Configuration ======
if command -v fzf &> /dev/null; then
    # Gruvbox colors for fzf
    export FZF_DEFAULT_OPTS='
        --color=bg+:#3c3836,bg:#282828,spinner:#fb4934,hl:#928374
        --color=fg:#ebdbb2,header:#928374,info:#8ec07c,pointer:#fb4934
        --color=marker:#fb4934,fg+:#ebdbb2,prompt:#fb4934,hl+:#fb4934
    '
    
    # Use fd if available
    if command -v fd &> /dev/null; then
        export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    fi
    
    # Enable fzf key bindings
    [ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash
    [ -f /usr/share/doc/fzf/examples/completion.bash ] && source /usr/share/doc/fzf/examples/completion.bash
fi

# ====== Starship Prompt ======
if command -v starship &> /dev/null; then
    eval "$(starship init bash)"
fi

# ====== Environment Variables ======
export EDITOR=nvim
export VISUAL=nvim
export BROWSER=firefox
export PAGER=less

# Less colors (Gruvbox)
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'

# ====== Welcome Message ======
if command -v neofetch &> /dev/null; then
    neofetch
fi

# Show helpful SDR commands on login
if [ -t 0 ]; then
    echo ""
    echo "🛰️  SDR Quick Commands:"
    echo "  sdr         - Launch SDR++"
    echo "  adsb        - Monitor aircraft (ADS-B)"
    echo "  ais         - Monitor ships (AIS)"
    echo "  weather     - Receive weather satellite"
    echo ""
fi
