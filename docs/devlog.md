# Development Log

## 2027-01-01 — RHEL Environment and Cluster Provisioning

### Environment

- Host: Red Hat Enterprise Linux 10.3
- Kernel: 6.12.0-264.29.1.el10_3.x86_64
- Container engine: Podman 6.1.4
- kind: v0.33.0
- Kubernetes: v1.36.4
- Helm: v4.3.3
- Container runtime: containerd 2.3.4

### Infrastructure

The local kind cluster was created using the pinned
kindest/node:v1.36.4 image digest.

The setup script installed:

- kube-prometheus-stack chart 97.3.1
- KEDA chart 2.21.2

### Verification

- Clean cluster creation completed successfully.
- Kubernetes node reached Ready status.
- Monitoring workloads reached Running status.
- KEDA workloads reached Running status.
- External metrics API reported Available=True.
- Helm releases reported deployed status.
- A second setup run reused the existing cluster.

### Scope

This validates local infrastructure provisioning and repeatability.

It does not yet validate:

- Application metrics collection.
- Forecast generation.
- Predicted metrics publication.
- Predictive scaling decisions.
- Performance improvements over reactive autoscaling.

### Next Work

Implement the sample workload and metrics collection before
starting the forecasting component.

## 2027-01-01 — Documentation Fixes (#9)

- PR #12 described the forecasting service as Go. That did not match the plan:
  Python for v0, with a possible Go port of the in-cluster runtime decided
  from benchmark results. README and architecture doc are corrected.
- Added a note explaining the disabled control-plane scrape targets on kind.
- Checked the README links; all returned HTTP 200.
