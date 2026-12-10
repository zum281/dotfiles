##############
### Prompt ###
##############

autoload -U promptinit; promptinit
autoload -Uz add-zsh-hook

zstyle :prompt:pure:custom:prefix color '#FF7979'
zstyle :prompt:pure:path color '#FF9633'
zstyle :prompt:pure:git:branch color '#F5F5DC'
zstyle :prompt:pure:git:arrow color '#87CEEB'
zstyle :prompt:pure:prompt:success color '#FF9633'
zstyle :prompt:pure:execution_time color '#605C4D'
zstyle :prompt:pure:git:stash show yes
zstyle :prompt:pure:environment:node_version show yes
# trailing space: the glyph renders wider than one cell
zstyle :prompt:pure:environment:node_version symbol '⬢ '

prompt_precmd() {
  # must stay first, or $? is lost
  last_status=$?
}
# must be registered before `prompt pure`: Pure renders from its own precmd
add-zsh-hook precmd prompt_precmd

prompt pure

# single line: Pure's PROMPT expands this between the info and the symbol
prompt_newline=' '

typeset -gA git_status_colors=(
  '~' '#FF7979'
  '+' '#A3E39A'
  '!' '#F0E68C'
  '?' '#87CEEB'
)

prompt_pure_precustom() {
  (( last_status )) && psvar[22]="[$last_status]"

  local part
  prompt_git_status=
  for part in ${=prompt_pure_git_dirty}; do
    prompt_git_status+=" %F{${git_status_colors[${part[1]}]}}$part%f"
  done
}

# psvar can't carry colors, so swap Pure's dirty marker for a variable;
# registered after `prompt pure` because Pure rebuilds PROMPT in its precmd
color_git_status() {
  PROMPT=${PROMPT/'%15v'/'${prompt_git_status}'}
}
add-zsh-hook precmd color_git_status

# overrides a Pure internal to replace `*` with counts; recheck on upgrade
prompt_pure_async_git_dirty() {
  prompt_pure_async_print_generation
  local output
  output=$(GIT_OPTIONAL_LOCKS=0 command git status --porcelain 2>/dev/null)
  local -a lines=(${(f)output})
  local -a conflicted=(${(M)lines:#(DD|AA|U?|?U) *})
  local -a changed=(${lines:#(DD|AA|U?|?U) *})
  local -a staged=(${(M)changed:#[^ ?]*}) unstaged=(${(M)changed:#?[^ ?]*})
  local -a untracked=(${(M)lines:#\?\?*}) counts
  (( $#conflicted )) && counts+="~$#conflicted"
  (( $#staged )) && counts+="+$#staged"
  (( $#unstaged )) && counts+="!$#unstaged"
  (( $#untracked )) && counts+="?$#untracked"
  (( $#counts )) || return 0
  print -rn -- " $counts"
  return 1
}

# overrides a Pure internal to add counts to the arrows; recheck on upgrade
prompt_pure_check_git_arrows() {
  local arrows
  (( ${2:-0} )) && arrows+=⇣$2
  (( ${1:-0} )) && arrows+=⇡$1
  [[ -n $arrows ]] || return
  typeset -g REPLY=$arrows
}
