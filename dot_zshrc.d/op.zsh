# vim: ft=zsh:
# 1Password (`op inject`) default secret fallback — loaded AFTER ~/.zshenv,
# ~/.zprofile, and ~/.zshrc.d/local.zsh so explicit machine values always win.
# Never invokes `op` during shell startup; sources the 0600 cache in <1ms if present.

_op_cache="${XDG_CACHE_HOME:-$HOME/.cache}/op-env/secrets.sh"
[[ -r "$_op_cache" ]] && source "$_op_cache"
unset _op_cache

op-sync() {
  local tpl="${XDG_CONFIG_HOME:-$HOME/.config}/secrets/secrets.sh.tpl"
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/op-env/secrets.sh"
  mkdir -p -m 700 "${cache:h}"
  local session_args=()
  if [[ -z "${OP_SERVICE_ACCOUNT_TOKEN:-}" ]] && ! op whoami >/dev/null 2>&1; then
    local tok
    tok=$(op signin --raw) || return $?
    session_args=(--session "$tok")
  fi
  op inject "${session_args[@]}" -f -i "$tpl" -o "$cache" || return $?
  source "$cache"
  echo "Synced 1Password defaults -> $cache"
}

op-clear() { rm -f "${XDG_CACHE_HOME:-$HOME/.cache}/op-env/secrets.sh"; }
op-run() { op run --env-file="${XDG_CONFIG_HOME:-$HOME/.config}/secrets/env.op" -- "$@"; }
