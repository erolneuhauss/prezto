# ~/.zprezto/runcoms/aliases.zsh

# MIXED ALIASES
alias ap='ansible-playbook'
# bat uses less as pager. Switching to moar as default pager conflicts
alias cat='bat --style="plain" --paging=never'

# alias gt='gitea'

# ArgoCD Aliases
alias ac='argocd'
alias acl='argocd login --core'
alias acapp='argocd app'
alias acappg='argocd app get'
alias acapps='argocd app list'
alias acappsync='argocd app sync'
alias acappdel='argocd app delete'
alias acappdiff='argocd app diff'
alias acappset='argocd app set'
alias acappup='argocd app update'
alias acapphist='argocd app history'
alias acapprollback='argocd app rollback'
alias acproj='argocd proj'
alias acprojs='argocd proj list'
alias acprojget='argocd proj get'
alias acprojdel='argocd proj delete'
alias acprojset='argocd proj set'

alias docker=podman
alias pbcopy='win32yank.exe -i'
alias clip='win32yank.exe -i'
alias yank='win32yank.exe -i'
alias yless="jless --yaml"
# https://www.chezmoi.io/
alias cm="chezmoi --config $HOME/.config/chezmoi/chezmoi.${WORKPLACE:-unknown}.toml"
# Status
alias cmd="cm diff"
alias cmst="cm status"
alias cmdoc="cm doctor"
alias cmma="cm managed"
# Editing source
alias cma="cm add"
alias cmf="cm forget"
alias cmr="cm re-add"
alias cme="cm edit"
alias cmea="cm edit --apply"
alias cmcd="cm cd"
# Updating target
alias cmap="cm apply"
alias cmup="cm update"
alias cmug="cm upgrade"
# git
alias cmgws="cm git -- status"
alias cmgwd="cm git -- diff"
alias cmgia="cm git -- add"
alias cmgcm="cm git -- commit -m"
alias cmgp="cm git -- push"
alias cmgRl="cm git -- remote --verbose"

# GNOME-specific
# alias clip='gpaste-client'
# alias clipo='gpaste-client --oneline | bat'
alias lg="lazygit"
alias gdis="git restore"
# alias tfaa='tfa -auto-approve'
# alias tfda='tfd -auto-approve'
# alias fuck="fuck -y"

# tmux
alias t="tmux attach || tmux new"
alias ta="tmux attach"
alias tl="tmux ls"

# Basic commands
alias jl='jira issue list'
alias jv='jira issue view'
alias je='jira issue edit'
alias jc='jira issue comment add'
alias jm='jira issue move'

# Common lists
alias jmine='jira issue list --jql "assignee = currentUser() AND statusCategory != Done" --plain --columns TYPE,KEY,SUMMARY,STATUS,PRIORITY'
alias junassigned='jira issue list --jql "assignee is EMPTY AND statusCategory != Done" --plain --columns TYPE,KEY,SUMMARY,STATUS,PRIORITY'

# Plain, pipe-friendly output
alias jlp='jira issue list --plain --columns TYPE,KEY,SUMMARY,STATUS,PRIORITY'

alias ec2list='aws ec2 describe-instances --no-cli-pager --query "Reservations[*].Instances[*].[InstanceId,InstanceType,join('\'','\'',Tags[?Key=='\''Name'\''].Value),State.Name] | [] | sort_by(@, &[2])" --output table'
alias exdo='export do=("--dry-run=client" "--output=yaml")'
alias k=kubectl
alias kcnc="kubectl run --rm --restart Never --stdin --tty busybox --image public.ecr.aws/docker/library/busybox:glibc -- nc -z -v -w1 "
alias kctx=kubectx
alias kcwget="kubectl run --rm --restart Never --stdin --tty busybox --image public.ecr.aws/docker/library/busybox:glibc -- wget --spider --timeout=1 "
alias kns=kubens
alias kgapps="kubectl -n argo-cd get application"

alias ls='eza --icons=always --color=always --no-user'
alias l='ls --almost-all --oneline' # ls -1A        # Lists in one column, hidden files.
alias ll='ls --long'
alias llg='ll --git'
alias la='ll --all'
alias lm='la | moar"' # Lists human readable sizes, hidden files through pager
alias lld='ll --only-dirs'
alias lk='ll --sort size' # Lists sorted by size, largest last.
alias lkr='ll --sort size --reverse'
alias lt='ll --sort time' # Lists sorted by date, most recent last.
alias ltr='ll --sort time --reverse'
alias tree='ll --tree --level 2'
alias tree2='ll --tree --level 3'
alias tree3='ll --tree --level 4'

alias myip="curl http://ipecho.net/plain; echo"
alias mo='molecule'
alias ping='ping -c3'
alias vim="nvim"
alias vimdiff="nvim -d"
alias nvimdiff="nvim -d"

alias sa='alias | rg -i'

# https://github.com/clvv/fasd

# Fasd comes with some useful aliases by default:
alias a='fasd -a'        # any
alias s='fasd -si'       # show / search / select
alias d='fasd -d'        # directory
alias f='fasd -f'        # file
alias sd='fasd -sid'     # interactive directory selection
# alias sf='fasd -sif'     # interactive file selection

# Jump immediately to fasd's best matching directory
alias z='fasd_cd -d'     # cd, same functionality as j in autojump
# alias zz='fasd_cd -d -i' # cd with interactive selection

alias v='f -e nvim'    # quick opening files with vim
alias m='f -e mplayer' # quick opening files with mplayer
alias o='a -e open'    # quick opening files with open
