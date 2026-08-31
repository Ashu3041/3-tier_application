#!/bin/bash
set -euo pipefail

INSTANCE_ID="i-0d6a7158feb8f3bd1"
FILE_TO_FIND="../backend/.env.docker"

if [[ ! -f "$FILE_TO_FIND" ]]; then
    echo "ERROR: Target file '$FILE_TO_FIND' not found." >&2
    exit 1
fi

IPV4_ADDRESS=$(aws ec2 describe-instances \
    --instance-ids "$INSTANCE_ID" \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text 2>/dev/null || true)

if [[ -z "$IPV4_ADDRESS" || "$IPV4_ADDRESS" == "None" ]]; then
    echo "ERROR: Failed to retrieve a valid Public IP for instance $INSTANCE_ID." >&2
    exit 1
fi

TARGET_URL="FRONTEND_URL=\"http://${IPV4_ADDRESS}:5173\""

if grep -q "^FRONTEND_URL=" "$FILE_TO_FIND"; then
    sed -i "s|^FRONTEND_URL=.*|$TARGET_URL|g" "$FILE_TO_FIND"
else
    echo "$TARGET_URL" >> "$FILE_TO_FIND"
fi

echo "Successfully updated $FILE_TO_FIND with $TARGET_URL"
