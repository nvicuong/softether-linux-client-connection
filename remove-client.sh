set -euo pipefail

# ---------- Load Configuration ----------
source vpn_config
source "$(dirname "$0")/vpn_utils.sh"

check_sudo

# ---------- Confirmation ----------
echo -e "${YELLOW}WARNING:${RESET} This will delete VPN account \"$USERNAME\" and NIC \"$NIC_NAME\"."
read -rp "Are you sure you want to continue? [y/N]: " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    warn "Operation cancelled by user."
    exit 0
fi

# ---------- Begin Cleanup ----------
log "Stopping SoftEther VPN client service (if running)..."
sudo "$CLIENT_DIR/vpnclient" stop >/dev/null 2>&1 || true
ok "VPN client stopped."

sleep 1

# ---------- Start client (needed for vpncmd commands) ----------
log "Starting SoftEther VPN client..."
sudo "$CLIENT_DIR/vpnclient" start >/dev/null
sleep 2

# ---------- Delete VPN account ----------
if "$CLIENT_DIR/vpncmd" /CLIENT localhost /CMD AccountList | grep -q "$USERNAME"; then
    log "Deleting VPN account: $USERNAME"
    "$CLIENT_DIR/vpncmd" /CLIENT localhost /CMD AccountDelete "$USERNAME" >/dev/null
    ok "VPN account '$USERNAME' deleted successfully."
else
    warn "VPN account '$USERNAME' not found. Skipping deletion."
fi
sleep 1

# ---------- Delete NIC ----------
if "$CLIENT_DIR/vpncmd" /CLIENT localhost /CMD NicList | grep -q "$NIC_NAME"; then
    log "Deleting virtual network interface: $NIC_NAME"
    "$CLIENT_DIR/vpncmd" /CLIENT localhost /CMD NicDelete "$NIC_NAME" >/dev/null
    ok "Virtual NIC '$NIC_NAME' deleted successfully."
else
    warn "NIC '$NIC_NAME' not found. Skipping deletion."
fi
sleep 1

# ---------- Stop client ----------
log "Stopping SoftEther VPN client service..."
sudo "$CLIENT_DIR/vpnclient" stop >/dev/null
ok "SoftEther VPN client service stopped."

# ---------- Final message ----------
echo -e "\n${GREEN}✅ Cleanup completed successfully.${RESET}"
