# ~/.zprezto/runcoms/functions.zsh
# ripgrep->fzf->vim [QUERY]
rfv() (
  RELOAD='reload:rg --column --color=always --smart-case {q} || :'
  OPENER='if [[ $FZF_SELECT_COUNT -eq 0 ]]; then
            nvim {1} +{2}     # No selection. Open the current line in Vim.
          else
            nvim +cw -q {+f}  # Build quickfix list for the selected items.
          fi'
  fzf --disabled --ansi --multi \
      --bind "start:$RELOAD" --bind "change:$RELOAD" \
      --bind "enter:become:$OPENER" \
      --bind "ctrl-o:execute:$OPENER" \
      --bind 'alt-a:select-all,alt-d:deselect-all,ctrl-/:toggle-preview' \
      --delimiter : \
      --preview 'bat --style=full --color=always --highlight-line {2} {1}' \
      --preview-window '~4,+{2}+4/3,<80(up)' \
      --query "$*"
)

# this is not really an issue, because
# gfc https://gitlab.com/mmanuelgg/jira-notes.nvim ~/gitlab.com/mmanuelgg/jira-notes.nvim
# produces any number of parent directories
# cg() {
#   source "$HOME/.local/bin/clonegit.sh" "${1}"
# }

# zsh doesn't have a builtin help command
help(){
    bash -c "help $@"
}

gtauth() {
  printf 'protocol=https\nhost=gitea-cove.dke.deutz.com\n\n' | git credential fill \
    | sed -n 's/^password=//p' | gt auth login --credential-store file --yes --with-token
}

# Usage: gprl --head change/dad-358-configure-alpakahof-prod-cluster
gprl() {
  gitea pr list "$@" --json number,title,url \
  | jq -r '.[] | "#\(.number)  \(.title)  \(.url)"'
}

# JIRA_* variables set here /home/k679290/gitea-cove.dke.deutz.com/.envrc
jira-active-sprint() {
  acli jira board list-sprints --id "$JIRA_BOARD" --json \
    | jq -r '.sprints[] | select(.state=="active") | .id' | head -n1
}

jira-sprint-add() {
  # local sprint; sprint=$(jira-active-sprint)
  # [ -z "$sprint" ] && { echo "No active sprint on board $JIRA_BOARD" >&2; return 1; }
  local body; body=$(printf '%s\n' "$@" | jq -R 'ascii_upcase' | jq -sc '{issues: .}')
  curl -s -o /dev/null -w "sprint $sprint: HTTP %{http_code}\n" \
    -u "$JIRA_USER:$JIRA_TOKEN" -X POST \
    -H "Content-Type: application/json" \
    -d "$body" \
    "$JIRA_URL/rest/agile/1.0/sprint/$sprint/issue"
}

# jira cli
jstart() {
  jira issue move "$1" "Move to In Progress"
}

jhold() {
  jira issue move "$1" "Move to On Hold"
}

jopen() {
  jira issue move "$1" "Move to Open"
}

jreview() {
  jira issue move "$1" "Tech Review"
}

jprod() {
  jira issue move "$1" "Ready for PROD"
}

jwontdo() {
  jira issue move "$1" "Won´t do"
}

jdone() {
  local key=$1
  local file comment

  [[ -n $key ]] || {
    echo "Usage: jdone DAD-380" >&2
    return 2
  }

  file=$(mktemp --suffix=.md) || return 1
  "${JIRA_EDITOR:-${VISUAL:-${EDITOR:-nvim}}}" "$file"

  if [[ ! -s $file ]]; then
    echo "Empty comment; $key was not changed." >&2
    rm -f "$file"
    return 1
  fi

  comment=$(<"$file")
  rm -f "$file"

  jira issue move "$key" "Move to Done" --comment "$comment"
}

function kube-toggle() {
  if (( ${+POWERLEVEL9K_KUBECONTEXT_SHOW_ON_COMMAND} )); then
    unset POWERLEVEL9K_KUBECONTEXT_SHOW_ON_COMMAND
  else
    POWERLEVEL9K_KUBECONTEXT_SHOW_ON_COMMAND='kubectl|helm|kubens|oc|istioctl|kogito|k9s|helmfile|flux|stern'
  fi
  p10k reload
  if zle; then
    zle push-input
    zle accept-line
  fi
}

zle -N kube-toggle

# Interactively select a frecent fasd directory using fzf.
unalias zz 2>/dev/null

zz() {
  local dir

  dir=$(
    fasd -sd |
      fzf \
        --preview-window=hidden \
        --height=40% \
        --layout=reverse \
        --info=inline \
        --nth=2.. \
        --tac \
        --no-sort \
        --query="$*" \
        --accept-nth=2..
  ) || return

  [[ -n $dir ]] && builtin cd -- "$dir"
}

# Interactively select a frecent fasd file using fzf.
unalias sf 2>/dev/null

sf() {
  local file

  file=$(
    fasd -sf |
      fzf \
        --height=40% \
        --layout=reverse \
        --info=inline \
        --nth=2.. \
        --tac \
        --no-sort \
        --query="$*" \
        --accept-nth=2..
  ) || return

  [[ -n $file ]] && nvim "$file"
}

# Complete assigned, unfinished Jira issue keys for `jira issue move`.
# jira-cli's generated completion handles every other argument.
_jira_my_issue_keys() {
  local -a issues
  local key description

  while IFS=$'\t' read -r key description; do
    [[ $key == [[:alnum:]]##-[[:digit:]]## ]] || continue
    issues+=("${key}:${description}")
  done < <(
    jira issue list \
      --jql 'assignee = currentUser() AND statusCategory != Done' \
      --plain \
      --columns TYPE,KEY,SUMMARY,STATUS 2>/dev/null |
      awk 'NR > 1 {
        type=$1
        key=$2
        status=$NF

        if ($(NF-2) == "On" && $(NF-1) == "Hold" && $NF == "(WIP)") {
          status="On Hold (WIP)"
          NF-=3
        } else if ($(NF-1) == "In" && $NF == "Progress") {
          status="In Progress"
          NF-=2
        } else if ($(NF-1) == "Tech" && $NF == "Review") {
          status="Tech Review"
          NF-=2
        } else {
          NF--
        }

        $1=""
        $2=""
        sub(/^ +/, "")
        summary=$0

        # Fixed-width fields stay aligned in completion menus; tabs do not,
        # because every entry already has a differently sized completion prefix.
        printf "%s\t%-10s  %-56s  %s\n", key, type, summary, status
      }'
  )

  _describe -t jira-my-issues 'assigned Jira issue' issues
}
# Layer issue-key completion over jira-cli's generated Zsh completion.
_jira_with_my_issues() {
  if (( CURRENT == 4 )) && [[ $words[2] == issue ]] &&
     [[ $words[3] == (move|mv|transition) ]]; then
    _jira_my_issue_keys
    return
  fi

  _jira "$@"
}
