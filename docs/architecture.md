# Architecture

> Status: this describes the intended design. Components are marked as built only when the milestone is merged. No performance claims are made until the benchmark (M7) produces data.

## Idea

HPA and KEDA react after load arrives, and new pods need time to become ready.
predictive-scaler forecasts load one *startup time* ahead and publishes it as a
Prometheus metric. KEDA's built-in Prometheus trigger scales on that metric, so
no custom scaler or operator is needed for the MVP.

```mermaid
flowchart LR
    L[Locust load] --> A[Sample app]
    A -- scrape --> P[(Prometheus)]
    P -- request-rate history --> F[Forecaster]
    F -- predicted_requests_per_sec --> P
    P -- trigger query --> K[KEDA]
    K -- manages --> H[HPA]
    H -- scales pods --> A
```

## End-to-end flow

1. **Traffic**: clients (Locust in tests) send requests to the workload.
2. **Metrics**: the app exposes `http_requests_total`; a ServiceMonitor
   (label `release: monitoring`) makes Prometheus scrape it.
3. **Forecast**: every interval the forecaster queries Prometheus for recent
   request rate, fits a seasonal model (Holt-Winters first), and predicts the
   rate `horizon` seconds ahead.
4. **Publish**: the forecaster exposes the safe result as
   `predicted_requests_per_sec`; Prometheus scrapes it like any other target.
5. **Scale**: a KEDA ScaledObject with a Prometheus trigger queries that metric.
   KEDA creates and feeds an HPA, which sets the replica count.
6. **Result**: pods start before the predicted load arrives.

## Differentiators

- **Startup-aware horizon**: `horizon = measured pod startup-to-ready time`
  plus a margin covering scrape, forecast and HPA sync intervals. Measured per
  workload, not a fixed window.
- **Safety rails**: publish `max(forecast, current demand)`; use the forecast
  only when its confidence band is narrow enough; never scale down on a
  forecast alone; fall back to the current (reactive) value when the forecast
  is unreliable. How the fallback is wired is an open design question (M6).
- **Benchmark**: same app and load curve under plain HPA, reactive KEDA and
  predictive, on public traces, with raw data published.

## Design decisions

- Extends HPA/KEDA rather than replacing them.
- Python forecaster for fast iteration; a Go rewrite or a KEDA external scaler
  is possible later, not in the MVP.
- The forecaster can only fail safe: if it stops, the metric goes stale and
  scaling must fall back to reactive behaviour (to be verified in M6).

## Known limits

- kind runs on one node: pod-level behaviour only, no node autoscaling.
- Prediction only helps on workloads with some repeatable pattern.
- The staging Kubernetes node image is not KEDA-supported; the final benchmark
  must use a released version.

## Milestones

M1 sample app, M2 load generator, M3 baselines, M4 forecaster, M5 ScaledObject,
M6 horizon and safety rules, M7 benchmark harness. See the GitHub issues.
