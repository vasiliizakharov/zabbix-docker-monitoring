# Triggers

| Name | Severity | Condition |
|------|----------|-----------|
| Container {#NAME}: exited | Average | `state[{#NAME}] = "exited"` |
| Container {#NAME}: unhealthy | High | `healthcheck.status[{#NAME}] = "unhealthy"` |
| Container {#NAME}: restart spike | Warning | `change(restarts[{#NAME}]) > {$ZBX.DOCKER.RESTART.LIMIT}` |

The healthcheck trigger only fires when the image declares a `HEALTHCHECK`.
Containers without one report `none` and the trigger stays silent.

## Macros

| Macro | Default |
|-------|---------|
| `{$ZBX.DOCKER.RESTART.LIMIT}` | `3` |

## Best practice

Pin the LLD update interval to 5 minutes (default). Larger Docker hosts
with thousands of containers can overload the agent if discovery runs every
minute.
