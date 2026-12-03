{{ range $wname, $wspec := .Workloads }}
{{ range $rname, $rspec := $wspec.resources }}
{{ if eq $rspec.type "service" }}
{{ range $targetSvcName, $targetSvcCfg := $.Compose.services }}
{{ if eq (dig "annotations" "compose.score.dev/workload-name" "" $targetSvcCfg) $rname }}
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
