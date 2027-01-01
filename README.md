# Predictive Scaler

**Exploring workload-aware predictive autoscaling for Kubernetes using Prometheus and KEDA.**

## Why this project?

Autoscaling is an important part of running applications on Kubernetes. Tools like HPA and KEDA help applications handle changing workloads by adding or removing pods as demand changes.

However, most autoscaling decisions are reactive. They happen after an increase in load has already been detected.

For example, when an application suddenly starts receiving more requests, Kubernetes can trigger additional replicas. But those pods still need time to start, initialize, and become ready. By the time they can handle traffic, the application may already be experiencing higher response times.

I wanted to explore whether there is a way to make this process more proactive — **predict an increase in demand and give Kubernetes a chance to scale before the traffic actually arrives.**

That's the idea behind Predictive Scaler.

## What I'm building

The project explores using historical application metrics to estimate upcoming demand and use those predictions to support Kubernetes scaling decisions.

The planned architecture brings together:

- **Prometheus** for collecting and querying application metrics.
- **Python** for implementing the forecasting service.
- **KEDA** for consuming predicted metrics through its built-in Prometheus scaler.
- **Kubernetes** for managing application replicas through HPA.

Predictive Scaler is intended to extend existing autoscaling approaches, not replace HPA or KEDA.

The proposed flow is straightforward: a Python forecasting service reads historical request-rate data from Prometheus and publishes predicted demand as a Prometheus metric. KEDA consumes that metric and uses it to drive workload scaling through HPA.

This is the intended design, not an implemented feature yet. The forecasting algorithm and its effectiveness still need to be evaluated. See [docs/architecture.md](docs/architecture.md).

## Areas I'm exploring

There are a few challenges I want to work through as the project develops.

### 1. Workload-aware forecasting

Not every application starts at the same speed. Some pods become ready in a few seconds, while others may take several minutes.

Using the same prediction window for every workload might not make much sense.

I want to explore whether the forecast horizon can be based on the workload's measured startup and readiness time, rather than using one fixed value for everything.

### 2. Safer scaling decisions

A prediction is only an estimate, so the system shouldn't blindly act on every forecast.

Some safeguards I want to investigate include:

- Taking current demand into account alongside predicted demand.
- Considering forecast confidence before making scaling decisions.
- Avoiding scale-down decisions based only on predictions.
- Defining safe reactive behaviour when forecasts are unavailable or unreliable.

These safeguards are design goals. Their implementation and behaviour need to be tested.

### 3. Reproducible benchmarking

An interesting idea is not necessarily a useful solution. I also want to test whether predictive scaling actually makes a measurable difference.

I'll compare three approaches:

- Kubernetes HPA.
- Reactive KEDA.
- Predictive Scaler using KEDA.

The comparison will look at response times, scaling behaviour, resource usage, and forecasting accuracy.

I want the results to come from repeatable tests rather than assumptions about how predictive autoscaling should perform.

## Technology Stack

| Component | Technology |
|---|---|
| Container orchestration | Kubernetes |
| Local development | kind |
| Monitoring and metrics | Prometheus |
| Autoscaling integration | KEDA |
| Workload management | Kubernetes HPA |
| Forecasting service | Python (planned) |
| Time-series analysis | statsmodels (planned) |
| Forecasting algorithm | To be evaluated |
| Metrics integration | Prometheus Python client (planned) |
| Deployment | Helm (planned) |
| Load testing | Locust (planned) |

## Prior Art and Related Work

Predictive autoscaling is already an active area of work, and there are several existing projects worth learning from.

Some of the projects I'm studying include:

- [PredictKube](https://docs.predictkube.com/) – Provides predictive scaling through KEDA using Prometheus metrics and a prediction service.
- [Kedastral](https://github.com/kedastral/kedastral) – An open-source predictive autoscaling companion for KEDA, written in Go. It integrates through KEDA's external scaler interface and offers forecasting models, an operator, and backtesting.
- [Predictive Horizontal Pod Autoscaler](https://github.com/jthomperoo/predictive-horizontal-pod-autoscaler) – Extends Kubernetes HPA with statistical forecasting models.
- [Crane EffectiveHPA](https://github.com/gocrane/crane) – Extends HPA with prediction-driven and other scaling strategies.

These projects provide useful starting points and reference implementations, and some, Kedastral in particular, are much further along than this one.

Rather than claiming a completely new approach, I want to explore a combination of workload-aware forecast horizons based on measured startup time, safeguards around predictive decisions, and repeatable comparisons against reactive autoscaling.

I haven't benchmarked against any of these projects.

This is an area I'm continuing to investigate as the implementation develops.

## Development Status

**Early development — experimental project.** The infrastructure setup has been tested, but predictive autoscaling has not yet been implemented or benchmarked.

The current development environment is RHEL 10.3 using kind with Podman. Prometheus and KEDA have been installed successfully, and the Kubernetes external metrics API has been verified.

The setup script has passed clean-install and existing-cluster reuse tests. Application metrics collection, the Python forecasting service, and predictive scaling logic are still to be implemented.

See [docs/environment.md](docs/environment.md) for environment details and [docs/devlog.md](docs/devlog.md) for development progress.

Progress is tracked in GitHub issues:

- [ ] Reproducible cluster setup script ([#1](https://github.com/Shakeelkhuhro/predictive-scaler/issues/1))
- [ ] M1: sample HTTP app and ServiceMonitor ([#2](https://github.com/Shakeelkhuhro/predictive-scaler/issues/2))
- [ ] M2: Locust load generator ([#3](https://github.com/Shakeelkhuhro/predictive-scaler/issues/3))
- [ ] M3: HPA and reactive KEDA baselines ([#4](https://github.com/Shakeelkhuhro/predictive-scaler/issues/4))
- [ ] M4: first Python forecasting service ([#5](https://github.com/Shakeelkhuhro/predictive-scaler/issues/5))
- [ ] M5: KEDA ScaledObject on the predicted metric ([#6](https://github.com/Shakeelkhuhro/predictive-scaler/issues/6))
- [ ] M6: startup-aware horizon, safety rules and reactive fallback ([#7](https://github.com/Shakeelkhuhro/predictive-scaler/issues/7))
- [ ] M7: reproducible benchmark harness ([#8](https://github.com/Shakeelkhuhro/predictive-scaler/issues/8))

### Known limitations

- The test cluster is a single-node kind cluster, so results will reflect pod-level behaviour only.
- The current environment uses Kubernetes v1.36.4. Compatibility with the project's chosen KEDA and Kubernetes versions should be checked before benchmark results are treated as representative.
- Forecasting may provide limited benefit for workloads without repeatable demand patterns.
- Predictive scaling, forecasting accuracy, and fallback behaviour have not yet been validated.

I'm developing this step by step, testing each part and documenting what works, what doesn't, and what I learn along the way.

## Contributing

Suggestions, feedback, testing, and discussions are welcome.

If you're interested in Kubernetes autoscaling, KEDA, Prometheus, or time-series forecasting, I'd be glad to hear your thoughts.

## License

Apache License 2.0.
