# ~/.zprezto/runcoms/external.zsh

# https://github.com/kubernetes/minikube/issues/11348
# source <(minikube completion zsh | sed --expression='s/aliashash\["\([a-z]*\)"\]/aliashash[\1]/g')

# source <(flux completion zsh)
# source <(kustomize completion zsh)

eval "$(direnv hook zsh)"

# fasd is provided through Prezto’s fasd module in zpreztorc
# eval "$(fasd --init auto)"

# I would loved to used thefuck. But it is to slow with my setup and history function
# eval "$(thefuck --alias)"

# https://faun.pub/switch-easily-between-multiple-kubernetes-version-on-macos-9d61b9bc8287
# switch between cli tool versions with asdf
# asdf plugin add kubectl && asdf install kubectl 1.18.19 && asdf global kubectl 1.18.19
# source /usr/local/opt/asdf/libexec/asdf.sh

# FZF
# [ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
source <(fzf --zsh)

# Git object pickers powered by fzf
FZF_GIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/fzf-git.sh"
if [[ -r "$FZF_GIT_HOME/fzf-git.sh" ]]; then
  source "$FZF_GIT_HOME/fzf-git.sh"
fi

# jira-cli command completion plus dynamic completion of assigned issues.
if (( $+commands[jira] )); then
  source <(jira completion zsh)
  compdef _jira_with_my_issues jira
fi
