if status is-interactive
    # Commands to run in interactive sessions can go here
end

# ========= Editor -> neovim, but no vim modes on the command line

set -gx EDITOR nvim
set -gx VISUAL nvim
# Always use the default (emacs-style) key bindings, never vi mode
set -g fish_key_bindings fish_default_key_bindings

# ========= Thefuck -> terminal mistake corrector

thefuck --alias | source


# ========= Starship -> more pretty terminal

# Replaces default ls command with more collorfull & descriptive
alias ls "eza --color=always --long --git --icons=always --no-user --tree --level=1"
alias la "eza --long --all --git --icons=always --no-user"   # include dotfiles
alias lt "eza --tree --level=3 --icons=always --git-ignore"  # deeper tree


# ========= Bat -> syntax-highlighted cat (plain output when piped; `command cat` for the original)

alias cat "bat --paging=never --theme=TwoDark"


# ========= Zoxide -> better cd command

# Inits zoxide if it was not initialized
if command -sq zoxide
    zoxide init fish | source
else
    echo 'zoxide: command not found, please install it from https://github.com/ajeetdsouza/zoxide'
end

# Replaces defauld cd command with zoxide
alias z="cd"


# ========= Fzf -> fuzzy finder

eval "$(fzf --fish)"
export FZF_CTRL_T_OPTS="
  --walker-skip .git,node_modules,target
  --preview 'bat -n --color=always --theme=TwoDark {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'"


# ========= Kubecolor -> better k8s output

alias kubectl="kubecolor"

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


# ========= Git aliases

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
alias reload="exec fish"
alias ..="cd .."
alias ...="cd ../.."
alias ports="lsof -i -P -n | grep LISTEN"
alias myip="curl -s ifconfig.me"


# ========= Fzf pickers

# fcd [dir]: pick a directory and cd into it
function fcd
    set -l root .
    set -q argv[1]; and set root $argv[1]
    set -l d (find $root -path '*/.git' -prune -o -type d -print 2>/dev/null | fzf --preview 'eza --tree --level=1 --icons=always {}')
    and cd $d
end

# fbr: pick a local or remote branch and switch to it
function fbr
    set -l b (git for-each-ref --format='%(if)%(symref)%(then)%(else)%(refname:short)%(end)' refs/heads refs/remotes | string match -rv '^$' | fzf --preview 'git log --oneline --color=always -15 {}')
    or return
    git switch (string replace -r '^origin/' '' -- $b)
end

# fkill [signal]: pick one or more processes (Tab) and kill them
function fkill
    set -l sig 15
    set -q argv[1]; and set sig $argv[1]
    set -l pids (ps -eo pid,user,%cpu,command | sed 1d | fzf -m --header 'Tab to select multiple' | awk '{print $1}')
    test -n "$pids"; and kill -$sig $pids
end

# kpod [logs|exec] [shell]: pick a pod, then follow its logs (default) or exec into it
function kpod
    set -l pod (command kubectl get pods --no-headers -o custom-columns=:metadata.name | fzf --preview 'kubectl describe pod {}')
    or return
    set -l shell sh
    set -q argv[2]; and set shell $argv[2]
    switch "$argv[1]"
        case exec
            kubecolor exec -it $pod -- $shell
        case '*'
            kubecolor logs -f $pod
    end
end


# ========= Hardtime -> reminds you to use the aliases above

if status is-interactive
    set -l c00l_file (path resolve (status filename))
    set -l c00l_dir (path dirname $c00l_file)
    if test -f $c00l_dir/hardtime.fish
        source $c00l_dir/hardtime.fish
        # Watch only the aliases this file defines
        _hardtime_build (string match -rg '^alias ([^ =]+)' < $c00l_file)
    end
end
