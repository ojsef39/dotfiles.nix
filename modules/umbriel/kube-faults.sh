set -euo pipefail

context=$1

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
kubectl --context "$context" --request-timeout=15s get pods -A -o json >"$tmp/pods"
kubectl --context "$context" --request-timeout=15s get nodes -o json >"$tmp/nodes"

# Pod rule of sofka's faults filter (ctrl+z, pod_has_faults in src/app/rows.rs)
jq -cn --arg context "$context" --slurpfile pods "$tmp/pods" --slurpfile nodes "$tmp/nodes" '
  def cond($p; $t): any($p.status.conditions[]?; .type == $t and .status == "True");
  def running_ready: .ready == true and .state.running != null;
  def faulted:
    . as $p
    | ($p.status.containerStatuses // null) as $cs
    | if $p.metadata.deletionTimestamp then true
      elif $p.status.phase == "Succeeded" then false
      elif $p.status.phase != "Running" then true
      elif (cond($p; "Ready") | not) then true
      elif any($p.spec.readinessGates[]?; .conditionType == null or (cond($p; .conditionType) | not)) then true
      elif $cs == null or ($cs | length) == 0 then true
      elif any($cs[]; running_ready | not) then true
      elif ($p.spec.containers | length) != ($cs | length) then true
      else any($p.spec.initContainers[]?;
        .name as $n
        | (first($p.status.initContainerStatuses[]? | select(.name == $n)) // null) as $s
        | if $s == null then true
          elif .restartPolicy == "Always" then ($s | running_ready | not)
          else $s.state.terminated.exitCode != 0
          end)
      end;
  $pods[0] as $pods
  | $nodes[0] as $nodes
  | {
    context: $context,
    nodes: ($nodes.items | length),
    notReady: [$nodes.items[] | select(cond(.; "Ready") | not) | .metadata.name],
    faults: [$pods.items[] | select(faulted) | "\(.metadata.namespace)/\(.metadata.name)"]
  }'
