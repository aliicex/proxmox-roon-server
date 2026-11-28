#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: aliicex
# License: MIT | https://github.com
# Source: https://roon.app

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Dependencies"
$STD apt-get install -y \
  bzip2 \
  ffmpeg \
  libasound2t64 \
  libicu-dev
msg_ok "Installed Dependencies"

msg_info "Installing Roon Server"
mkdir -p /var/roon
curl -fsSL "https://roonlabs.net" -o /tmp/RoonServer_linuxx64.tar.bz2
tar -xjf /tmp/RoonServer_linuxx64.tar.bz2 -C /opt
rm -f /tmp/RoonServer_linuxx64.tar.bz2
/opt/RoonServer/check.sh
msg_ok "Installed Roon Server"

msg_info "Creating Systemd Service"
cat <<EOF >/etc/systemd/system/roonserver.service
[Unit]
Description=RoonServer
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
Environment=ROON_DATAROOT=/var/roon
Environment=ROON_ID_DIR=/var/roon
ExecStart=/opt/RoonServer/start.sh
Restart=on-abort

[Install]
WantedBy=multi-user.target
EOF
systemctl enable -q --now roonserver
msg_ok "Created Systemd Service"

motd_ssh
customize
cleanup_lxc
