# vim: ft=zsh:
# 1Password (`op`) default secret fallback — loaded AFTER ~/.zshenv, ~/.zprofile,
# and ~/.zshrc.d/local.zsh so explicit machine values always win.
# Never invokes `op` during shell startup; sources the 0600 cache in <1ms if present.

_op_env_cache="${XDG_CACHE_HOME:-$HOME/.cache}/op-env/secrets.sh"
if [[ -r "$_op_env_cache" ]]; then
  source "$_op_env_cache"
fi
unset _op_env_cache

op-sync() {
  op-env sync "$@" || return $?
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/op-env/secrets.sh"
  [[ -r "$cache" ]] && source "$cache"
}

alias op-status='op-env status'
alias op-clear='op-env clear'
alias op-run='op-env run --'
