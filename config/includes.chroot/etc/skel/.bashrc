# ~/.bashrc - IrisOS
# only for interactive shells
case $- in
    *i*) ;;
      *) return;;
esac

# history
HISTCONTROL=ignoreboth
HISTSIZE=5000
HISTFILESIZE=10000
shopt -s histappend
shopt -s checkwinsize
shopt -s globstar 2>/dev/null

# less for non-text files
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# tab completion
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
fi

# violet prompt
PS1='\[\e[38;2;157;124;216m\]\u@\h\[\e[0m\] \[\e[38;2;124;111;242m\]\w\[\e[0m\]\$ '

# colors + ls aliases
if [ -x /usr/bin/dircolors ]; then
    eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
fi
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

alias fetch='fastfetch --logo /etc/fastfetch/irisos.txt --logo-color-1 "38;2;157;124;216"'

# debian names these batcat / fdfind
command -v batcat >/dev/null 2>&1 && alias bat='batcat'
command -v fdfind >/dev/null 2>&1 && alias fd='fdfind'

# smarter cd
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"

# greeting: only in a real terminal
if [ -t 1 ] && command -v fastfetch >/dev/null 2>&1; then
    fastfetch
fi
