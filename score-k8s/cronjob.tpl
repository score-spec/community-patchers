{{ range $i, $m := .Manifests }}
{{ if and (eq $m.apiVersion "apps/v1") (eq $m.kind "Deployment") }}
{{ $name := dig "metadata" "annotations" "k8s.score.dev/workload-name" "" $m }}
{{ with index $.Workloads $name }}
{{ with dig "metadata" "annotations" "cronjob.score.dev/schedule" "" . | trim }}
{{/* Replace the Deployment so its selector, strategy and status are not copied to the CronJob. */}}
- op: set
  path: {{ $i }}
  value:
    apiVersion: batch/v1
    kind: CronJob
    metadata: {{ $m.metadata | mustToJson }}
    spec:
      schedule: {{ . | quote }}
      jobTemplate:
        spec:
          template: {{ $m.spec.template | mustToJson }}
- op: set
  path: {{ $i }}.spec.jobTemplate.spec.template.spec.restartPolicy
  value: OnFailure
{{ end }}
{{ end }}
{{ end }}
{{ end }}
