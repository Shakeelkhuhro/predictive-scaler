# Architecture

> Status: proposed design. The components described here are planned
> unless explicitly identified as implemented. No performance claims
> are made until reproducible benchmarks produce evidence.

## Overview

Predictive Scaler explores whether historical workload metrics can
help anticipate demand and support earlier Kubernetes scaling decisions.

The planned implementation uses a Python forecasting service that reads
historical application metrics from Prometheus and publishes predicted
demand as a Prometheus metric.

KEDA consumes the predicted metric through its built-in Prometheus
scaler and manages an HPA, which controls workload replicas.

Predictive Scaler extends existing Kubernetes autoscaling mechanisms.
It does not aim to replace HPA or KEDA.

## Proposed Architecture

```mermaid
flowchart LR
    L[Load generator] --> A[Sample application]
    A -- application metrics --> P[(Prometheus)]
    P -- historical metrics --> F[Python forecasting service]
    F -- predicted metric --> P
    P -- Prometheus query --> K[KEDA]
    K -- manages --> H[HPA]
    H -- replica changes --> A
```

## **End-to-End Flow**

1. **Traffic:** A load generator sends requests to the sample application.
2. **Metrics collection:** The application exposes request metrics.
   Prometheus collects them.
3. **Forecasting:** The Python service queries historical request-rate
   data from Prometheus and estimates future demand.
4. **Metric publication:** The service exposes its prediction as a
   Prometheus metric.
5. **Scaling:** A KEDA ScaledObject queries the predicted metric.
   KEDA creates and manages an HPA.
6. **Replica management:** The HPA adjusts the application's replica count.

## **Design Goals**

### **1. Workload-aware forecast horizon**

The forecast horizon should account for the workload's measured
startup-to-ready time.

The objective is to estimate demand far enough ahead to give new
replicas time to become ready.

The measurement method, calculation, and additional safety margin
still need to be designed and validated.

### **2. Safe scaling decisions**

Predictions are estimates and must not be treated as guaranteed demand.

Potential safeguards include:

- Consider current demand alongside predicted demand.
- Evaluate forecast confidence before using a prediction.
- Avoid scaling down based only on predicted demand.
- Define safe behaviour when predictions are missing, stale,
  or unreliable.

The fallback mechanism must be explicitly designed and tested.
A missing or stale metric must not be assumed to provide reactive
fallback automatically.

### **3. Reproducible evaluation**

The project will compare three approaches:

- Kubernetes HPA using a reactive metric.
- KEDA using a reactive metric.
- Predictive Scaler using a predicted metric through KEDA.

Evaluation should use repeatable workloads and record:

- Application response times.
- Scaling behaviour and replica counts.
- Resource consumption.
- Forecasting accuracy.

## **Technology Decisions**

- Implementation language: Python for v0, with a possible Go port of the in-cluster runtime after the benchmark.
- Metrics collection and storage: Prometheus.
- Autoscaling integration: KEDA's built-in Prometheus scaler.
- Replica management: Kubernetes HPA.
- Initial integration approach: publish a Prometheus metric rather
  than build a custom KEDA scaler or Kubernetes operator.
- Forecasting algorithm: to be evaluated.
- Project ownership: independent.

## **Current Implementation Status**

Implemented and validated:

- Local kind cluster provisioning.
- Prometheus installation.
- KEDA installation.
- Kubernetes external metrics API availability.
- Clean-install and existing-cluster reuse tests.

Not yet implemented:

- Sample application and application metrics.
- Load generation.
- Python forecasting service.
- Predicted metric publication.
- Predictive scaling integration.
- Forecast safety and fallback mechanisms.
- Benchmarking.

## **Known Limitations**

- The local kind cluster uses a single control-plane node.
- Infrastructure validation does not demonstrate predictive scaling.
- Forecasting accuracy has not been evaluated.
- Predictive scaling may provide limited benefit for workloads
  without repeatable demand patterns.
- Scaling safety and fallback behaviour remain untested.

## **Milestones**

- M1: Sample application and ServiceMonitor.
- M2: Load generator.
- M3: HPA and reactive KEDA baselines.
- M4: Initial Python forecasting service.
- M5: KEDA ScaledObject using the predicted metric.
- M6: Startup-aware horizon, safety rules, and reactive fallback.
- M7: Reproducible benchmark harness.

See the project GitHub issues for implementation tracking.
