#!/bin/bash
set -euo pipefail

# ---------- Config ----------
source vpn_config
source "$(dirname "$0")/vpn_utils.sh"
check_sudo
LOG_DIR="$CLIENT_DIR"/client_log
LATEST_LOG=$(sudo ls -t $LOG_DIR | head -n 1)

# ---------- Check dependencies ----------
if ! command -v dhclient &>/dev/null; then
    log "dhclient not found. Installing..."
    sudo apt update -y
    sudo apt install -y isc-dhcp-client || {
        error "Failed to install dhclient."
        exit 1
    }
fi

log "Stopping SoftEther VPN client..."
sudo $CLIENT_DIR/vpnclient stop || true
sleep 2

# Start the SoftEther client
log "Starting SoftEther VPN client..."
sudo $CLIENT_DIR/vpnclient start
sleep 3

# Connect to the VPN server
read -sp "Enter $USERNAME password: " VPN_PASS
echo
log "Setting VPN password..."
$CLIENT_DIR/vpncmd /CLIENT localhost /CMD AccountPasswordSet $USERNAME /PASSWORD:$VPN_PASS /TYPE:radius

log "Connecting to VPN server..."
$CLIENT_DIR/vpncmd /CLIENT localhost /CMD AccountConnect $USERNAME
sleep 5

# Check connection status
log "Checking VPN account connection status..."
$CLIENT_DIR/vpncmd /CLIENT localhost /CMD AccountList
sleep 3

# Refresh IP address info from VPN
echo $LATEST_LOG

if [ -z "$LOG_DIR/$LATEST_LOG" ] || [ ! "$(sudo test -f "$LOG_DIR/$LATEST_LOG" && echo ok)" = "ok" ]; then
    error "No VPN log file found in $LOG_DIR"
    exit 1
fi

# Get the latest 10 lines for analysis
LOG_TAIL=$(sudo tail -n 10 "$LOG_DIR/$LATEST_LOG")

if echo "$LOG_TAIL" | grep -q "Now connected."; then
    log "VPN connection successful."
elif echo "$LOG_TAIL" | grep -q "User authentication failed"; then
    error "VPN authentication failed. Please check username/password."
    exit 1
elif echo "$LOG_TAIL" | grep -q "disconnected or it failed"; then
    error "VPN connection failed or disconnected. See log for details."
    exit 1
else
    warn "Unable to determine VPN status from logs. Proceeding with caution..."
fi

log "Requesting IP address for vpn_$NIC_NAME..."
sudo dhclient vpn_$NIC_NAME || {
    error "Failed to obtain IP address via dhclient."
    exit 1
}

# Show routing table
log "Current routing table:"
ip r

# Configure DNS resolver
log "Getting DNS to VPN gateway..."

VPN_GATEWAY=$(ip route | grep "via" | grep "vpn_$NIC_NAME" | awk '{print $3}')

if [ -z "$VPN_GATEWAY" ]; then
    VPN_GATEWAY=$(ip route | grep "vpn_$NIC_NAME" | head -n1 | awk '{print $3}')
fi

if [ -n "$VPN_GATEWAY" ]; then
    log "Detected VPN gateway: $VPN_GATEWAY"
    sudo cp /etc/resolv.conf /etc/resolv.conf.bak 2>/dev/null || true

    if ! grep -q "$VPN_GATEWAY" /etc/resolv.conf 2>/dev/null; then
        log "Inserting nameserver $VPN_GATEWAY at the top using sed..."
        sudo sed -i "1inameserver $VPN_GATEWAY" /etc/resolv.conf
    else
        logs "nameserver $VPN_GATEWAY already exists in /etc/resolv.conf."
    fi
else
    warn "Could not determine VPN gateway. Skipping DNS configuration."
fi

# Verify connection again
log "Verifying VPN connection status..."
$CLIENT_DIR/vpncmd /CLIENT localhost /CMD AccountList

ok "VPN connection setup completed successfully!"

