#!/bin/bash
# =========================================
# SoftEther VPN Client Setup Script
# Author: Cuong Nguyen
# Date: $(date +"%Y-%m-%d")
# =========================================

set -euo pipefail

# ---------- Config ----------
source vpn_config
source "$(dirname "$0")/vpn_utils.sh"
check_sudo

# ---------- Script ----------
log "Building SoftEther VPN Client..."
make -C "$CLIENT_DIR" >/dev/null
ok "Build completed successfully."
sleep 1

log "Starting SoftEther VPN Client service..."
sudo $CLIENT_DIR/vpnclient start >/dev/null
sleep 2

# Verify client started properly
if sudo pgrep vpnclient >/dev/null; then
    ok "SoftEther client service is running."
else
    error "SoftEther client failed to start."
    exit 1
fi
sleep 1

log "Checking SoftEther client status..."
$CLIENT_DIR/vpncmd /TOOLS /CMD check || {
    error "SoftEther check failed. Please review logs."
    exit 1
}
ok "SoftEther environment check passed."
sleep 1

log "Creating virtual network adapter: $NIC_NAME"
$CLIENT_DIR/vpncmd /CLIENT localhost /CMD NicCreate "$NIC_NAME" >/dev/null || {
    warn "NIC $NIC_NAME may already exist, skipping creation."
}
ok "Virtual NIC '$NIC_NAME' is ready."
sleep 1

log "Creating VPN account configuration..."
$CLIENT_DIR/vpncmd /CLIENT localhost /CMD AccountCreate "$USERNAME" \
    /SERVER:"$VPN_SERVER_DOMAIN":"$VPN_SERVER_PORT" \
    /HUB:"$HUB" \
    /USERNAME:"$USERNAME" \
    /NICNAME:"$NIC_NAME"
ok "VPN account '$USERNAME' created successfully."

log "SoftEther VPN Client setup completed successfully."
echo -e "\n${GREEN}✅ All steps executed successfully.${RESET}"

