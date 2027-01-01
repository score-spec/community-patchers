#!/bin/bash
set -o errexit

implementations=$(ls -d */)
for implementation in $implementations;
do
  echo "## Testing implementation ${implementation}:"
  cd $implementation
  patchers=$(ls *.tpl)
  for patcher in $patchers;
  do
    echo "#### With ${patcher}:"
    ${implementation%?} init --patch-templates $patcher
    ${implementation%?} generate score.yaml
    if [[ $implementation == score-k8s/ && $patcher == cronjob.tpl ]]; then
      score-k8s generate score.yaml score-cronjob.yaml
      schedule=$(yq ea -e '[select(.metadata.name == "print-date")] | select(length == 1) | .[0] |
        select(.apiVersion == "batch/v1" and .kind == "CronJob" and
        .spec.selector == null and .spec.strategy == null and
        .spec.jobTemplate.spec.template.spec.restartPolicy == "OnFailure" and
        .spec.jobTemplate.spec.template.spec.containers[0].command[0] == "date") |
        .spec.schedule' manifests.yaml)
      [[ $schedule == "*/5 * * * *" ]]
      yq -e 'select(.kind == "Deployment" and .metadata.name == load("score.yaml").metadata.name)' manifests.yaml >/dev/null
    fi
    rm -r .${implementation%?}
  done
  cd ..
done