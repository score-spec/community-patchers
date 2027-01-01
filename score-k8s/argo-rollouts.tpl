{{ range $i, $m := .Manifests }}
{{ if and (eq $m.apiVersion "apps/v1") (eq $m.kind "Deployment") }}
{{ $name := dig "metadata" "annotations" "k8s.score.dev/workload-name" "" $m }}
{{ with index $.Workloads $name }}
{{ if eq (dig "metadata" "annotations" "rollouts.score.dev/strategy" "" .) "canary" }}
- op: set
  path: {{ $i }}.apiVersion
  value: argoproj.io/v1alpha1
- op: set
  path: {{ $i }}.kind
  value: Rollout
{{/* Four replicas allow one canary Pod at 25% unless a replica count was already set. */}}
- op: set
  path: {{ $i }}.spec.replicas
  value: {{ dig "spec" "replicas" 4 $m }}
- op: set
  path: {{ $i }}.spec.strategy
  value:
    canary:
      steps:
        - setWeight: 25
        - pause:
            duration: 30s
- op: delete
  path: {{ $i }}.status
{{ end }}
{{ end }}
{{ end }}
{{ end }}
