#!/bin/bash
set -euo pipefail

# ---------- Config ----------
source vpn_config
source "$(dirname "$0")/vpn_utils.sh"
check_sudo

# ---------- Script ----------
log "Disconnecting VPN account: $USERNAME"

# Disconnect account
$CLIENT_DIR/vpncmd /CLIENT localhost /CMD AccountDisconnect $USERNAME || true

# Stop client
sudo $CLIENT_DIR/vpnclient stop || true

# Restore DNS
if [ -f /etc/resolv.conf.bak ]; then
    log "Restoring previous DNS configuration..."
    sudo mv /etc/resolv.conf.bak /etc/resolv.conf
else
    VPN_GATEWAY=$(ip route | grep "vpn_$NIC_NAME" | head -n1 | awk '{print $3}')
    if [ -n "$VPN_GATEWAY" ]; then
        log "Removing VPN nameserver ($VPN_GATEWAY) from /etc/resolv.conf..."
        sudo sed -i "/^nameserver $VPN_GATEWAY$/d" /etc/resolv.conf
    fi
fi

ok "VPN disconnected and DNS restored."

