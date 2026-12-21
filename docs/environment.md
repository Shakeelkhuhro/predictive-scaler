# Tested Development Environment

This document records the local environment used during the initial
development of Predictive Scaler.

## Host Environment

| Component | Version / Configuration |
|---|---|
| Host OS | Ubuntu 24.04.5 LTS |
| Environment | WSL2 |
| Docker Engine | 29.1.3 |
| kind | v0.34.0-alpha+c1ced7f87986a2 |
| kubectl | v1.38.0 |
| Helm | v3.22.2 |

## Kubernetes Cluster

| Component | Version / Configuration |
|---|---|
| Cluster name | predictive |
| Kubernetes node version | v1.38.0 |
| Node image OS | Debian GNU/Linux 13 (trixie) |
| Container runtime | containerd 2.4.3 |
| Node role | Single control-plane |
| Node status | Ready |

## Installed Helm Releases

| Component | Helm chart version | Application version |
|---|---|---|
| KEDA | 2.21.2 | 2.21.2 |
| kube-prometheus-stack | 96.9.1 | Prometheus Operator v0.96.0 |

## Initial Verification

At the time of recording:

- The kind control-plane node was Ready.
- All three KEDA deployments were available.
- The three monitoring deployments returned by the deployment check
  were available.
- Both Helm releases reported a deployed status.

These checks confirm that the initial development environment is running.
They do not yet demonstrate that predictive autoscaling is working.

## Known Compatibility Consideration

KEDA 2.21 documents Kubernetes v1.34 through v1.36 as its tested
compatibility window.

The current development cluster runs Kubernetes v1.38.0, which is
outside that published window.

KEDA and the monitoring components are running in this environment,
but this combination should be treated as an experimental setup rather
than a verified supported configuration.

For reproducible testing and benchmarking, the project should use a
released Kubernetes version within KEDA's documented tested window.

## Development Notes

- The kind version currently installed is an alpha build.
- Initial image pulls took several minutes in the WSL2 environment.
- Cluster and chart versions should be pinned when creating a fresh
  development environment.
- Environment compatibility should be checked again when dependencies
  are upgraded.
