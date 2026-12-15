#!/bin/bash

# Prints the instance ID of a running instance, prompting if there is more
# than one.

# Get running instances
instances=$(aws ec2 describe-instances --region us-east-2 \
    --filters "Name=instance-state-name,Values=running" \
    --query 'Reservations[*].Instances[*].[InstanceId,LaunchTime]' \
    --output text)

# Count the number of running instances
instance_count=$(echo "$instances" | grep -c .)

if [ "$instance_count" -eq 0 ]; then
    echo "No running instances found." >&2
    exit 1
elif [ "$instance_count" -eq 1 ]; then
    # Single instance - connect directly
    echo "$instances" | awk '{print $1}'
else
    # Multiple instances - let user choose
    echo "Multiple running instances found:" >&2
    echo >&2

    # Display instances with numbers
    i=1
    while IFS=$'\t' read -r instance_id launch_time; do
        echo "[$i] Instance: $instance_id, Started: $launch_time" >&2
        ((i++))
    done <<< "$instances"
    echo >&2

    read -r -p "Select instance number (1-$instance_count): " selection

    # Validate selection
    if [[ ! "$selection" =~ ^[0-9]+$ ]] || [ "$selection" -lt 1 ] || [ "$selection" -gt "$instance_count" ]; then
        echo "Invalid selection." >&2
        exit 1
    fi

    # Get the selected instance ID
    echo "$instances" | sed -n "${selection}p" | awk '{print $1}'
fi
