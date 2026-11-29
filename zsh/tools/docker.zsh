# Docker's CLI, on Kiri's engine. On macOS, Kiri's docker and kiri commands are in ~/.kiri/bin, after
# anything else on PATH (as Kiri's own setup adds it), so a docker installed some other way wins.
[[ -d $HOME/.kiri/bin ]] && path+=("$HOME/.kiri/bin")
(( $+commands[docker] )) || return 0

alias d='docker'
alias dps='docker ps'
alias dc='docker compose'
alias dcu='docker compose up'
alias dcd='docker compose down'
(( $+commands[lazydocker] )) && alias lzd='lazydocker'

dstop() {
  local containers
  containers="$(docker ps -q)" || return 1
  if [[ -z $containers ]]; then
    echo "No running containers"
    return 0
  fi
  docker stop ${(f)containers}
}
