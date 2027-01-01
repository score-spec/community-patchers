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
    if [[ $implementation == score-k8s/ && $patcher == argo-rollouts.tpl ]]; then
      score-k8s generate score.yaml score-argo-rollouts.yaml
      yq ea -e '
        [select(.metadata.name == "rollouts-demo")] | select(length == 2) |
        (.[] | select(.kind == "Service") | .spec.selector) as $selector |
        .[] | select(.kind == "Rollout" and .apiVersion == "argoproj.io/v1alpha1" and
          .spec.replicas == 4 and .spec.strategy.canary.steps[0].setWeight == 25 and
          .spec.strategy.canary.steps[1].pause.duration == "30s" and
          .spec.template.spec.containers[0].image == "argoproj/rollouts-demo:blue" and
          ($selector | length) > 0 and (.spec.selector.matchLabels | to_json) == ($selector | to_json) and
          (.spec.template.metadata.labels | contains($selector)))
      ' manifests.yaml >/dev/null
      yq -e 'select(.kind == "Deployment" and .metadata.name == load("score.yaml").metadata.name)' manifests.yaml >/dev/null
    fi
    rm -r .${implementation%?}
  done
  cd ..
done