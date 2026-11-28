#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/aliicex/proxmox-roon-server/main"
source <(curl -fsSL https://raw.githubusercontent.com/community-scripts/core/main/core/build.func)

APP="Roon Server"
var_tags="${var_tags:-media;audio;music}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-2048}"
var_disk="${var_disk:-8}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_unprivileged="${var_unprivileged:-1}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -d /opt/RoonServer ]]; then
    msg_error "No ${APP} Installation Found!"
    exit 233
  fi

  msg_info "Updating OS and Dependencies"
  $STD apt-get update
  $STD apt-get -y upgrade
  msg_ok "Updated OS and Dependencies"

  msg_info "Restarting Roon Server"
  systemctl restart roonserver
  msg_ok "Restarted Roon Server"
  msg_ok "Updated successfully!"
  exit
}

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW} Open any Roon Remote app on your network to connect and configure your Core.${CL}"
echo -e "${INFO}${YW} Container IP Address: ${BGN}${IP}${CL}"
