#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

instance_id=$("$SCRIPT_DIR/select-instance.sh")
[ $? -eq 0 ] || exit 1

echo "Connecting to instance $instance_id via SSM..."
"$SCRIPT_DIR/ssm-ssh.sh" "$instance_id"
