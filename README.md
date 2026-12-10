# helm-charts

A repository of custom helm charts.

To access charts from this from the cli repository add it:

```sh
helm repo add b-team https://b-team-hq.github.io/helm-charts/
helm repo update b-team
```

To include a chart from this repository in an umbrella chart, include it in your dependencies in your `Chart.yaml` file.

```yaml
apiVersion: v2
name: example-chart
description: A Helm chart for Kubernetes
type: application

version: 0.1.0

appVersion: "1.16.0"

dependencies:
  - name: "vllm"
    version: "0.4.1"
    repository: "https://b-team-hq.github.io/helm-charts/"
```

Or via kustomize:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

namespace: model-serving

helmCharts:
  - name: vllm
    repo: "https://b-team-hq.github.io/helm-charts/"
    version: 0.4.1
    releaseName: my-vllm-instance
    namespace: model-serving
    valuesFile: values.yaml
```