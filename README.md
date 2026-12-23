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

The initial idea is to bring together a few existing tools:

- **Prometheus** for collecting and querying application metrics.
- **Python** for analysing historical request rates and forecasting future demand.
- **KEDA** for consuming predicted metrics through its Prometheus scaler.
- **Kubernetes** for managing application replicas.

I see this as an extension to existing autoscaling approaches, not a replacement for HPA or KEDA. The aim is to see whether adding a forecasting layer can make scaling more responsive to upcoming traffic changes.

In outline: a Python forecaster reads request-rate history from Prometheus and publishes its prediction as a Prometheus metric. KEDA's built-in Prometheus scaler then acts on that metric, so no custom scaler or operator is needed for the first version. See [docs/architecture.md](docs/architecture.md) for the intended design.

## Areas I'm exploring

There are a few challenges I want to work through as the project develops.

### 1. Workload-aware forecasting

Not every application starts at the same speed. Some pods become ready in a few seconds, while others may take several minutes.

Using the same prediction window for every workload might not make much sense.

I want to explore whether the forecast horizon can be based on the workload's measured startup and readiness time, rather than using one fixed value for everything.

### 2. Safer scaling decisions

A prediction is only an estimate, so the system shouldn't blindly act on every forecast.

Some of the safeguards I want to explore include:

- Taking current demand into account alongside predicted demand.
- Considering forecast confidence before making scaling decisions.
- Avoiding scale-down decisions based only on predictions.
- Falling back to normal reactive scaling when forecasts are unreliable.

The idea is to make predictive scaling useful without making it a source of unnecessary scaling or instability.

### 3. Reproducible benchmarking

An interesting idea is not necessarily a useful solution. I also want to test whether predictive scaling actually makes a measurable difference.

I'll compare three approaches:

- Kubernetes HPA
- Reactive KEDA
- Predictive Scaler with KEDA

The comparison will look at response times, scaling behaviour, resource usage, and forecasting accuracy.

I want the results to come from repeatable tests rather than assumptions about how predictive autoscaling should perform.

## Technology Stack

| Component | Technology |
|---|---|
| Container orchestration | Kubernetes |
| Local development | kind |
| Monitoring | Prometheus |
| Autoscaling | KEDA |
| Forecasting | Python |
| Time-series analysis | statsmodels |
| Metrics integration | Prometheus Client |
| Deployment | Helm (planned) |
| Load testing | Locust (planned) |

## Prior Art and Related Work

Predictive autoscaling is already an active area of work, and there are several existing projects worth learning from.

Some of the projects I'm studying include:

- [PredictKube](https://docs.predictkube.com/) – Provides predictive scaling through KEDA using Prometheus metrics and a prediction service.
- [Kedastral](https://github.com/kedastral/kedastral) – An open-source predictive autoscaling companion for KEDA, written in Go. It integrates through KEDA's external scaler interface and offers several forecasting models, an operator and backtesting.
- [Predictive Horizontal Pod Autoscaler](https://github.com/jthomperoo/predictive-horizontal-pod-autoscaler) – Extends Kubernetes HPA with statistical forecasting models.
- [Crane EffectiveHPA](https://github.com/gocrane/crane) – Extends HPA with prediction-driven and other scaling strategies.

These projects provide useful starting points and reference implementations, and some, Kedastral in particular, are much further along than this one. Rather than claiming a completely new approach, I want to explore a different combination of ideas: workload-aware forecast horizons based on measured startup time, safeguards around predictive decisions, and repeatable comparisons against reactive autoscaling. I haven't benchmarked against any of these projects.

This is an area I'm continuing to investigate as the implementation develops.

## Development Status

**Early development — experimental project.** Nothing here is benchmarked yet, and no performance claims are made.

I'm building the environment locally on WSL2 using kind. Prometheus and KEDA are installed and their metrics APIs verified. The forecasting and predictive scaling parts are still to be implemented.

Progress is tracked in GitHub issues:

- [ ] Reproducible cluster setup script ([#1](https://github.com/Shakeelkhuhro/predictive-scaler/issues/1))
- [ ] M1: sample HTTP app and ServiceMonitor ([#2](https://github.com/Shakeelkhuhro/predictive-scaler/issues/2))
- [ ] M2: Locust load generator ([#3](https://github.com/Shakeelkhuhro/predictive-scaler/issues/3))
- [ ] M3: HPA and reactive KEDA baselines ([#4](https://github.com/Shakeelkhuhro/predictive-scaler/issues/4))
- [ ] M4: first forecaster ([#5](https://github.com/Shakeelkhuhro/predictive-scaler/issues/5))
- [ ] M5: KEDA ScaledObject on the predicted metric ([#6](https://github.com/Shakeelkhuhro/predictive-scaler/issues/6))
- [ ] M6: startup-aware horizon, safety rules and reactive fallback ([#7](https://github.com/Shakeelkhuhro/predictive-scaler/issues/7))
- [ ] M7: reproducible benchmark harness ([#8](https://github.com/Shakeelkhuhro/predictive-scaler/issues/8))

### Known limitations

- The test cluster is a single-node kind cluster, so results will reflect pod-level behaviour only.
- The development environment currently uses a staging Kubernetes node image that KEDA hasn't tested; the final benchmark will move to a supported release. See [docs/environment.md](docs/environment.md).
- Forecasting only helps on workloads with some repeatable pattern.

I'm developing this step by step, testing each part and documenting what works, what doesn't, and what I learn along the way.

## Contributing

Suggestions, feedback, testing, and discussions are welcome.

If you're interested in Kubernetes autoscaling, KEDA, Prometheus, or time-series forecasting, I'd be glad to hear your thoughts.

## License

Apache License 2.0.
