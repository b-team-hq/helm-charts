# helm-charts

[![GitHub](https://img.shields.io/badge/GitHub-repo-blue.svg)](https://github.com/b-team-hq/helm-charts)

[![Release Charts](https://img.shields.io/github/actions/workflow/status/b-team-hq/helm-charts/release.yml?branch=main&logo=helm&label=release)](https://github.com/b-team-hq/helm-charts/actions/workflows/release.yml)

[![Lint and Test Charts](https://img.shields.io/github/actions/workflow/status/b-team-hq/helm-charts/lint-test.yml?branch=main&logo=github&label=lint-test)](https://github.com/b-team-hq/helm-charts/actions/workflows/lint-test.yml)

A repository of custom helm charts.

To access charts from this from the repository with the cli add it:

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