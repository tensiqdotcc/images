#!/bin/bash
# Boots a slim Tensiq Core locally (no CUDA) and checks what a renter meets: SSH with their key,
# the banner and prompt, a clean environment, tidy keys, and a restart that never touches their
# work. An operator's own checks (site/test/sealed.sh) run too when present.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
image=tensiq-core-smoke
names=()
cleanup() {
  for name in "${names[@]}"; do docker rm -f "$name" >/dev/null 2>&1 || true; done
  [ -n "${extra_image:-}" ] && docker rmi -f "$extra_image" >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT
pass() { printf '  ok    %s\n' "$1"; }
fail() { printf '  FAIL  %s\n' "$1"; exit 1; }

host_env=()
# shellcheck source=/dev/null
[ -r "$here/site/test/sealed.sh" ] && . "$here/site/test/sealed.sh"

docker build --progress=plain --build-arg SLIM=1 --build-arg UBUNTU_MIRROR="${UBUNTU_MIRROR:-}" -f "$here/core/Dockerfile" -t "$image" "$here" >"$work/build.log" 2>&1 \
  || { tail -n 40 "$work/build.log"; fail "core builds"; }
ssh-keygen -q -t ed25519 -N "" -C "renter@laptop" -f "$work/key"

start() {
  local name="$1" from="$2"
  shift 2
  names+=("$name")
  docker run -d --name "$name" -p 127.0.0.1::22 -e PUBLIC_KEY="$(cat "$work/key.pub")" \
    -e JUPYTER_PASSWORD=x ${host_env[@]+"${host_env[@]}"} "$@" "$from" >/dev/null
}
booted() {
  for _ in $(seq 1 240); do
    docker exec "$1" test -s /run/tensiq/booted 2>/dev/null && return 0
    [ "$(docker inspect -f '{{.State.Running}}' "$1")" = true ] || return 1
    sleep 0.5
  done
  return 1
}
port_of() { docker port "$1" 22 | head -n1 | sed 's/.*://'; }
ssh_in() {
  local port="$1"
  shift
  ssh -q -tt -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR \
    -o ConnectTimeout=5 -i "$work/key" -p "$port" root@127.0.0.1 "$@"
}
wait_port() { for _ in $(seq 1 30); do nc -z 127.0.0.1 "$1" 2>/dev/null && return 0; sleep 0.5; done; return 1; }

# A first start.
start tq-smoke "$image"
booted tq-smoke || fail "boots"
pass "boots"
port="$(port_of tq-smoke)"
wait_port "$port" || fail "SSH answers"
# shellcheck disable=SC2016
out="$(ssh_in "$port" 'bash -lic "echo PROMPT=\$PS1; exit"' 2>&1)"
grep -q "Tensiq" <<<"$out" || fail "banner on login"
pass "SSH with the renter's key, banner shown"
grep -q "PROMPT=.*■" <<<"$out" || fail "prompt"
pass "Tensiq prompt"
[ "$(ssh -q -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -i "$work/key" -p "$port" root@127.0.0.1 'echo quiet' 2>&1)" = quiet ] || fail "a command over SSH prints nothing of ours"
pass "a command over SSH prints nothing of ours (scp, rsync and sftp stay clean)"
[ "$(docker exec tq-smoke cat /proc/1/comm)" = tini ] || fail "PID 1 reaps"
pass "PID 1 is an init that reaps finished processes"
for pid in 1 $(docker exec tq-smoke pgrep -x sshd | head -n1); do
  docker exec tq-smoke bash -c "tr '\0' '\n' < /proc/$pid/environ" | grep -qiE "JUPYTER_PASSWORD|PUBLIC_KEY" && fail "environment of $pid is clean"
done
pass "PID 1 and sshd carry none of what the host passed in"
docker exec tq-smoke test ! -e /opt/tensiq/once || fail "first-start material is gone"
pass "what only a first start needs is gone after it"
docker exec tq-smoke /usr/local/bin/tensiq version | grep -q '"image": "core"' || fail "tensiq version"
pass "tensiq version"

# Keys: a comment that arrives late is removed, the key and its options stay.
docker exec tq-smoke bash -c "echo 'no-pty,command=\"echo hi\" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEexampleexampleexampleexampleexampleexample00 laptop-agent' >> /root/.ssh/authorized_keys"
sleep 7
docker exec tq-smoke grep -q "agent" /root/.ssh/authorized_keys && fail "late key comment removed"
docker exec tq-smoke grep -q 'no-pty,command="echo hi" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEexample' /root/.ssh/authorized_keys || fail "key and options kept"
ssh_in "$port" true || fail "renter still gets in after the key file was tidied"
pass "a late key comment is removed, keys and options stay, the renter still gets in"

# The renter's own work, named however they like, survives a restart, and the restart is not refused.
docker exec tq-smoke bash -c "mkdir -p /workspace/my-project && echo data > /workspace/my-project/file && echo 'export NOTE=mine' >> /root/.bashrc && echo keep > /root/notes.txt"
docker restart -t 10 tq-smoke >/dev/null
booted tq-smoke || fail "restarts"
port="$(port_of tq-smoke)"
wait_port "$port" || fail "SSH answers after a restart"
ssh_in "$port" true || fail "renter gets in after a restart"
docker exec tq-smoke test -s /workspace/my-project/file || fail "renter's folder survives"
docker exec tq-smoke test -s /root/notes.txt || fail "renter's file survives"
docker exec tq-smoke grep -q "NOTE=mine" /root/.bashrc || fail "renter's shell file untouched"
pass "a restart is never refused and never touches the renter's files"

# A stop ends within the grace time.
began=$(date +%s)
docker stop -t 10 tq-smoke >/dev/null
[ $(($(date +%s) - began)) -le 9 ] || fail "stops in order within the grace time"
pass "a stop ends the services in order, within the grace time"

declare -F sealed_checks >/dev/null && sealed_checks
echo "all passed"
