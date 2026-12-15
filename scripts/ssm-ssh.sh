#!/usr/bin/env bash
#
# SSH to an instance through SSM Session Manager. The server security group
# has no SSH ingress, so this is the only way in.
#
# Usage: ssm-ssh.sh <instance-id> [command...]
#
# Requires the AWS CLI Session Manager plugin:
# https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html

set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <instance-id> [command...]" >&2
  exit 1
fi

instance_id=$1
shift

if ! command -v session-manager-plugin >/dev/null 2>&1; then
  echo "session-manager-plugin is not installed. See" >&2
  echo "https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html" >&2
  exit 1
fi

ssh_args=(
  -o "ProxyCommand=aws ssm start-session --region us-east-2 --target %h --document-name AWS-StartSSHSession --parameters portNumber=%p"
)

if [ -n "${CLOJARS_SSH_KEY_FILE:-}" ]; then
  ssh_args+=(-i "$CLOJARS_SSH_KEY_FILE")
fi

exec ssh "${ssh_args[@]}" "ec2-user@${instance_id}" "$@"
