# shellcheck shell=bash
# Tensiq prompt: the lit node, the machine's name, the folder.
_tq_name="$(cat /run/tensiq/name 2>/dev/null)"
if [ -z "${NO_COLOR:-}" ]; then
  case "${COLORTERM:-}" in
    truecolor|24bit) _tq_hot='\[\e[38;2;46;125;255m\]' _tq_dim='\[\e[38;2;152;161;179m\]' ;;
    *) _tq_hot='\[\e[38;5;33m\]' _tq_dim='\[\e[38;5;248m\]' ;;
  esac
  _tq_off='\[\e[0m\]'
  _tq_bold='\[\e[1m\]'
fi
PS1="${_tq_hot}■${_tq_off} ${_tq_bold}${_tq_name:-tensiq}${_tq_off} ${_tq_dim}\w${_tq_off} \\$ "
unset _tq_name _tq_hot _tq_dim _tq_off _tq_bold
