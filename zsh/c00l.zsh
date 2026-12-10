# c00l shell config: zsh port of the c00l-fish-config repo
# Sourced from ~/.zshrc AFTER oh-my-zsh so these aliases and the prompt win.

# ========= Editor -> neovim, but no vim modes on the command line
export EDITOR="nvim"
export VISUAL="nvim"
# zsh switches to vi keys when EDITOR contains "vi"; force emacs keys instead
bindkey -e

# ========= Thefuck -> terminal mistake corrector
command -v thefuck >/dev/null && eval "$(thefuck --alias)"


# ========= Eza -> more colorful & descriptive ls
alias ls="eza --color=always --long --git --icons=always --no-user --tree --level=1"
alias la="eza --long --all --git --icons=always --no-user"   # include dotfiles
alias lt="eza --tree --level=3 --icons=always --git-ignore"  # deeper tree


# ========= Bat -> syntax-highlighted cat (plain output when piped; `command cat` for the original)
alias cat="bat --paging=never --theme=TwoDark"


# ========= Zoxide -> better cd command
if command -v zoxide >/dev/null; then
    # --cmd cd makes `cd` itself zoxide-powered (cdi = interactive picker)
    eval "$(zoxide init zsh --cmd cd)"
else
    echo 'zoxide: command not found, please install it from https://github.com/ajeetdsouza/zoxide'
fi
alias z="cd"


# ========= Fzf -> fuzzy finder
command -v fzf >/dev/null && source <(fzf --zsh)
export FZF_CTRL_T_OPTS="
  --walker-skip .git,node_modules,target
  --preview 'bat -n --color=always --theme=TwoDark {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'"


# ========= Kubecolor -> better k8s output
alias kubectl="kubecolor"
compdef kubecolor=kubectl 2>/dev/null
# Also works for OpenShift CLI
alias oc="env KUBECTL_COMMAND=oc kubecolor"

alias k="kubectl"
alias kgp="kubectl get pods"
alias kgs="kubectl get svc"
alias kgd="kubectl get deploy"
alias kga="kubectl get all"
alias kd="kubectl describe"
alias kl="kubectl logs -f"
alias kex="kubectl exec -it"
alias kctx="kubectl config use-context"
alias kns="kubectl config set-context --current --namespace"


# ========= Git aliases (override oh-my-zsh git plugin)
alias glo="git log --graph --oneline --decorate"
alias gs="git status"
alias gp="git pull"
alias ga="git add"
alias gcm="git commit -m"
alias gcam="git commit -am"
alias gc="git checkout"
alias gd="git diff"
alias gps="git push"
alias gpf="git push --force-with-lease"
alias gb="git branch"
alias gcb="git checkout -b"
alias gsw="git switch"
alias gds="git diff --staged"
alias gca="git commit --amend --no-edit"
alias gst="git stash"
alias gstp="git stash pop"
alias grb="git rebase"
alias grbc="git rebase --continue"
alias gl="git log --oneline -15"
alias gundo="git reset --soft HEAD~1"


# ========= Terraform aliases
alias tf="terraform"
alias tfp="terraform plan"
alias tfa="terraform apply"
alias tfmt="terraform fmt"
alias tfi="terraform init"
alias tfv="terraform validate"
alias tfd="terraform destroy"
alias tfo="terraform output"
alias tfs="terraform state list"
alias tfaa="terraform apply -auto-approve"


# ========= Everyday shortcuts
alias v="nvim"
alias reload="exec zsh"
alias ..="cd .."
alias ...="cd ../.."
alias ports="lsof -i -P -n | grep LISTEN"
alias myip="curl -s ifconfig.me"


# ========= Fzf pickers

# fcd [dir]: pick a directory and cd into it
fcd() {
    local d
    d=$(find "${1:-.}" -path '*/.git' -prune -o -type d -print 2>/dev/null |
        fzf --preview 'eza --tree --level=1 --icons=always {}') && cd "$d"
}

# fbr: pick a local or remote branch and switch to it
fbr() {
    local b
    b=$(git for-each-ref --format='%(if)%(symref)%(then)%(else)%(refname:short)%(end)' refs/heads refs/remotes |
        grep -v '^$' | fzf --preview 'git log --oneline --color=always -15 {}') || return
    git switch "${b#origin/}"
}

# fkill [signal]: pick one or more processes (Tab) and kill them
fkill() {
    local pids
    pids=$(ps -eo pid,user,%cpu,command | sed 1d |
        fzf -m --header 'Tab to select multiple' | awk '{print $1}')
    [[ -n "$pids" ]] && echo "$pids" | xargs kill -"${1:-15}"
}

# kpod [logs|exec] [shell]: pick a pod, then follow its logs (default) or exec into it
kpod() {
    local pod
    pod=$(command kubectl get pods --no-headers -o custom-columns=:metadata.name |
        fzf --preview 'kubectl describe pod {}') || return
    case "${1:-logs}" in
        exec) kubecolor exec -it "$pod" -- "${2:-sh}" ;;
        *)    kubecolor logs -f "$pod" ;;
    esac
}


# ========= Prompt (port of fish_prompt.fish)
setopt PROMPT_SUBST

# Like fish's prompt_pwd: ~ for $HOME, parent dirs shortened to 1 char
_c00l_prompt_pwd() {
    local p="${PWD/#$HOME/~}"
    [[ "$p" == "/" || "$p" == "~" ]] && { print -r -- "$p"; return }
    local -a parts=("${(@s:/:)p}")
    local out="" i
    for (( i = 1; i < ${#parts}; i++ )); do
        out+="${parts[i][1]}/"
    done
    print -r -- "${out}${parts[-1]}"
}

_c00l_precmd() {
    local last_status=$?
    local dir branch cluster status_part
    dir=$(_c00l_prompt_pwd)
    branch=$(command git symbolic-ref HEAD 2>/dev/null)
    branch=${branch#refs/heads/}
    cluster=$(command kubectl config current-context 2>/dev/null)

    if (( last_status != 0 )); then
        status_part="%B%F{red}${last_status} "$'\uF467'"%f%b"
    else
        status_part="%B%F{green}"$'\uEAB2'"%f%b"
    fi

    local branch_part=""
    [[ -n "$branch" ]] && branch_part="%B%F{green}"$'\U0001F33F'"~${branch//\%/%%} %f%b"

    PROMPT=$'\n'" %B%F{white}"$'\uEAB5'
    PROMPT+="%F{#02f4c0}"$'\uF2BD'" %n"
    PROMPT+="%F{white}@%F{#c5f9f9}%m "
    PROMPT+="%F{#02f4f4} "$'\uEAF7'" ${dir//\%/%%} "
    PROMPT+="%F{blue} "$'\U0001F6A2'"~${cluster//\%/%%} "
    PROMPT+="${branch_part}${status_part}"
    PROMPT+="%B%F{white}"$'\uEAB6'"%f%b"$'\n'
    PROMPT+="%B%F{green} "$'\uEB70'" %f%b"
    RPROMPT=""
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _c00l_precmd


# ========= Hardtime -> reminds you to use the aliases above
_c00l_dir=${${(%):-%x}:A:h}
if [[ -o interactive && -f $_c00l_dir/hardtime.zsh ]]; then
    source "$_c00l_dir/hardtime.zsh"
    # Watch only the aliases this file defines
    _hardtime_build ${(f)"$(sed -nE 's/^alias ([^=]+)=.*/\1/p' "$_c00l_dir/c00l.zsh")"}
fi
unset _c00l_dir
