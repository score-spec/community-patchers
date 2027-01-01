{{ range $wname, $wspec := .Workloads }}
{{ range $rname, $rspec := $wspec.resources }}
{{ if or (eq $rspec.type "service") (eq $rspec.type "service-port") }}
{{ $targetWorkload := dig "params" "workload" $rname $rspec }}
{{ range $targetSvcName, $targetSvcCfg := $.Compose.services }}
{{ if and (ne $targetWorkload $wname) (eq (dig "annotations" "compose.score.dev/workload-name" "" $targetSvcCfg) $targetWorkload) }}
{{ range $cname, $_ := $wspec.containers }}
- op: set
  path: services.{{ $wname }}-{{ $cname }}.depends_on.{{ $targetSvcName }}
  value:
    condition: service_started
    required: true
{{ end }}
{{ end }}
{{ end }}
{{ end }}
{{ end }}
{{ end }}
