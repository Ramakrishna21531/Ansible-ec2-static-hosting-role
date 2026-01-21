#!/bin/bash

# Get EC2 instance IP address from AWS metadata service
# First, try IMDSv2 (token-based, more secure)
TOKEN=$(curl -s --connect-timeout 2 -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600" 2>/dev/null)

if [ -n "$TOKEN" ]; then
  # IMDSv2 is available, use token
  INSTANCE_IP=$(curl -s --connect-timeout 2 -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4 2>/dev/null)
else
  # Fall back to IMDSv1 (older method)
  INSTANCE_IP=$(curl -s --connect-timeout 2 http://169.254.169.254/latest/meta-data/local-ipv4 2>/dev/null)
fi

if [ -n "$INSTANCE_IP" ]; then
  # Update index.html with the EC2 instance IP
  sed -i "s/(hostname)/$INSTANCE_IP/g" /var/www/html/index.html
  echo "Successfully updated index.html with IP: $INSTANCE_IP"
  exit 0
else
  echo "Error: Could not fetch EC2 instance IP from metadata service" >&2
  # Try to get hostname as fallback
  FALLBACK_IP=$(hostname -I | awk '{print $1}')
  if [ -n "$FALLBACK_IP" ]; then
    sed -i "s/(hostname)/$FALLBACK_IP/g" /var/www/html/index.html
    echo "Used fallback IP: $FALLBACK_IP" >&2
    exit 0
  fi
  exit 1
fi