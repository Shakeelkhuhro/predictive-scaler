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
- [Kedastral](https://github.com/kedastral/kedastral) – An open-source predictive autoscaling companion for KEDA, with support for different forecasting models.
- [Predictive Horizontal Pod Autoscaler](https://github.com/jthomperoo/predictive-horizontal-pod-autoscaler) – Extends Kubernetes HPA with statistical forecasting models.
- [Crane EffectiveHPA](https://gocrane.io/docs/tutorials/using-effective-hpa-to-scaling-with-effectiveness/) – Extends HPA with prediction-driven and other scaling strategies.

These projects provide useful starting points and reference implementations. Rather than claiming a completely new approach, I want to explore a different combination of ideas: workload-aware forecast horizons based on measured startup time, safeguards around predictive decisions, and repeatable comparisons against reactive autoscaling.

This is an area I'm continuing to investigate as the implementation develops.


## Development Status

**Early development — experimental project.**

I'm building the initial environment locally on WSL2 using kind.

Prometheus and KEDA are installed, and their core components and metrics APIs have been verified. The actual forecasting and predictive scaling integration are still to be implemented.

The next milestones are:

- [ ] Deploy a sample HTTP application.
- [ ] Collect request-rate metrics through Prometheus.
- [ ] Implement the first forecasting model.
- [ ] Expose predicted demand as a Prometheus metric.
- [ ] Connect the predicted metric to KEDA.
- [ ] Explore workload startup-time awareness.
- [ ] Add safety mechanisms and reactive fallback.
- [ ] Build a repeatable benchmarking environment.

I'm developing this step by step, testing each part and documenting what works, what doesn't, and what I learn along the way.

## Contributing

Suggestions, feedback, testing, and discussions are welcome.

If you're interested in Kubernetes autoscaling, KEDA, Prometheus, or time-series forecasting, I'd be glad to hear your thoughts.

## License

Apache License 2.0.
