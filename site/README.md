# Operator hooks

Files placed here are installed into `core` at build time and inherited by every image built on
it. The folder is mounted for that one build step only, so nothing else from it lands in a layer.

| Path in `site/`    | Installed as                   | Runs                                                      |
| ------------------ | ------------------------------ | --------------------------------------------------------- |
| `once/first-start` | `/opt/tensiq/once/first-start` | On a container's first start, before the machine is ready |
| `once/*`           | `/opt/tensiq/once/`            | Anything the first start needs, deleted right after it    |
| `settle`           | `/opt/tensiq/site/settle`      | Every few seconds for ten minutes, then every minute      |
| `test/sealed.sh`   | (not installed)                | Sourced by `test/smoke.sh` to add your own checks         |

`first-start` exits 0 when the machine may be handed over. Any other exit stops the start (the
container exits 70), unless the machine runs with `TQ_GUARD=report`, which only logs the result.
`once/lock`, when present, names a directory used as a lock while SSH is set up, for hosts that
set SSH up themselves at the same moment.

A later start of the same container never runs `first-start`: it holds the renter's work.
