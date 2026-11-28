#!/bin/bash
set -ex

# Install dependencies
dnf update -y
dnf install -y python3 python3-pip git

# Fetch app code
mkdir -p /opt/app
cd /opt/app
git init
git remote add origin https://github.com/your-username/scalable-web-app-aws.git
git config --global advice.detachedHead false

# Install Python requirements
pip3 install -r app/requirements.txt

# Get instance metadata for display
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)

# Run the app with systemd-like background process
nohup env INSTANCE_ID="$INSTANCE_ID" python3 app/app.py > /var/log/app.log 2>&1 &
