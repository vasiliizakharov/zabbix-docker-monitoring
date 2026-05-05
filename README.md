# zabbix-docker-monitoring

Zabbix 7.0 template for Docker hosts using only the `docker` CLI. No need
for Zabbix agent2 plugins, cAdvisor, or container exporters — just shell
calls to `docker ps` / `docker inspect`.

## What it monitors

- LLD of every container (running and stopped)
- Per container: state, restart count, healthcheck status
- Host totals: containers running / exited / paused / total
- Images count, volumes count

## Requirements

- Zabbix agent 5.0+
- Docker engine 19.03+ (anything modern)
- Zabbix user must be able to talk to the Docker daemon. Pick one:
  - `sudo usermod -aG docker zabbix` (simple, but grants root-equivalent)
  - Run a read-only [docker-socket-proxy] and set
    `DOCKER_HOST=tcp://127.0.0.1:2375` for the agent (recommended for
    multi-tenant nodes)

[docker-socket-proxy]: https://github.com/Tecnativa/docker-socket-proxy

## Install

```sh
sudo ./install.sh
```

If the agent runs as `zabbix` and that user is missing from the `docker`
group, the installer prints a hint. Then import `template/template.yaml`
in the Zabbix UI.

## Items

- `docker.containers.discovery` (LLD)
- `docker.containers.count.{running,exited,paused,total}`
- `docker.container.state[name]`
- `docker.container.restarts[name]`
- `docker.container.healthcheck.status[name]`
- `docker.images.count`, `docker.volumes.count`

## Triggers

See [docs/triggers.md](docs/triggers.md).

## Macros

| Macro | Default |
|-------|---------|
| `{$ZBX.DOCKER.RESTART.LIMIT}` | `3` |

## Troubleshooting

- `docker ps` returns "permission denied": agent is not in the `docker`
  group, or `DOCKER_HOST` is not pointing at the proxy. Restart the agent
  after `usermod -aG`.
- `state[name] = "missing"`: the container was removed between LLD and the
  next poll. Wait for the next discovery cycle to remove the prototype.

## License

MIT — see [LICENSE](LICENSE).
