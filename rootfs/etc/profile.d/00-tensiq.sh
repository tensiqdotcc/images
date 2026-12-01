# Tensiq: the machine's own settings in every login shell, and its banner on an interactive one.
if [ -r /run/tensiq/env ]; then
  set -a
  . /run/tensiq/env
  set +a
fi
case "$-" in
  *i*)
    [ -r /opt/tensiq/share/shell.sh ] && . /opt/tensiq/share/shell.sh
    [ -z "${TENSIQ_QUIET:-}" ] && timeout 3 /opt/tensiq/bin/tensiq banner 2>/dev/null
    ;;
esac
