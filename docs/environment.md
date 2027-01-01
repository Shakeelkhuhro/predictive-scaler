# Development Environment

This document records the environments used to develop and validate
Predictive Scaler. Historical and current environments are documented
separately to keep test results reproducible.

## Current Validation Environment

The latest clean-install validation was performed on RHEL 10.3.

### Host Environment

| Component | Version / Configuration |
|---|---|
| Host OS | Red Hat Enterprise Linux 10.3 |
| Kernel | 6.12.0-264.29.1.el10_3.x86_64 |
| Container engine | Podman 6.1.4 |
| kind | v0.33.0 |
| kubectl | v1.36.4 |
| Helm | v4.3.3 |

### Kubernetes Cluster

| Component | Version / Configuration |
|---|---|
| Cluster name | predictive |
| Kubernetes version | v1.36.4 |
| Node image | kindest/node:v1.36.4 |
| Node image digest | sha256:099e049362a1526b2db71494e1947aae99bd16290d7c895f2b7ea312e3cbfaed |
| Container runtime | containerd 2.3.4 |
| Node role | Single control-plane |
| Node status | Ready |

### Installed Helm Releases

| Component | Chart version |
|---|---|
| KEDA | 2.21.2 |
| kube-prometheus-stack | 97.3.1 |

### Validation Results

The following checks passed during clean installation:

- The kind cluster was created successfully.
- The control-plane node reached Ready status.
- kube-prometheus-stack installed successfully.
- KEDA installed successfully.
- Monitoring and KEDA workloads reached Running status.
- The Kubernetes external metrics API became Available.
- Both Helm releases reported a deployed status.

The setup script was also run against an existing cluster to verify
that it reuses the cluster and applies Helm upgrades.

These checks validate infrastructure provisioning. They do not
demonstrate that predictive autoscaling works.

## Historical Development Environment

The following environment was used during initial development.

| Component | Version / Configuration |
|---|---|
| Host OS | Ubuntu 24.04.5 LTS |
| Environment | WSL2 |
| Docker client | 29.1.3 |
| Docker server (Engine) | 29.10.0 |
| kind | v0.34.0-alpha+c1ced7f87986a2 |
| kubectl | v1.38.0 |
| Helm | v3.22.2 |
| Kubernetes node version | v1.38.0 |
| Node image OS | Debian GNU/Linux 13 (trixie) |
| Container runtime | containerd 2.4.3 |

Historical Helm releases:

| Component | Chart version |
|---|---|
| KEDA | 2.21.2 |
| kube-prometheus-stack | 96.9.1 |

The historical environment was functional, but its Kubernetes version
was outside KEDA 2.21's documented tested compatibility window.

## Reproducibility Notes

- The current setup script pins the kind node image by digest.
- Helm chart versions are pinned in the setup script.
- The setup script uses a dedicated kubeconfig.
- The local kind cluster uses a single control-plane node.
- Compatibility should be reviewed whenever Kubernetes, KEDA,
  kind, or monitoring chart versions change.
- Infrastructure installation and predictive autoscaling are
  separate validation stages.

## Disabled Scrape Targets on kind

`deploy/values-monitoring.yaml` disables scraping of etcd, kube-controller-manager,
kube-scheduler and kube-proxy. In kind these expose metrics only on localhost,
so Prometheus reports the targets as down.
