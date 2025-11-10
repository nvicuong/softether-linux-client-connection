GREEN="\033[1;32m"
RED="\033[1;31m"
YELLOW="\033[1;33m"
CYAN="\033[1;36m"
RESET="\033[0m"

# ---------- Logging ----------
log()   { echo -e "${CYAN}[INFO]${RESET} $1"; }
ok()    { echo -e "${GREEN}[OK]${RESET} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${RESET} $1"; }
error() { echo -e "${RED}[ERROR]${RESET} $1"; }

# ---------- Error handling ----------
cleanup() {
    warn "An error occurred. Stopping VPN client..."
    if [ -n "${CLIENT_DIR:-}" ]; then
        sudo "$CLIENT_DIR/vpnclient" stop >/dev/null 2>&1 || true
    fi
}

check_sudo() {
    if [ "$EUID" -ne 0 ]; then
        if ! command -v sudo &>/dev/null; then
            echo -e "${RED}[ERROR]${RESET} 'sudo' command not found. Please run this script as root."
            exit 1
        fi

        if ! sudo -n true 2>/dev/null; then
            echo -e "${YELLOW}[WARN]${RESET} This script requires sudo privileges."
            echo -e "${CYAN}→ Please enter your password to continue:${RESET}"
            sudo -v || {
                echo -e "${RED}[ERROR]${RESET} Failed to obtain sudo privileges."
                exit 1
            }
        fi
        ok "Sudo privileges verified."
    else
        ok "Running as root. Sudo not required."
    fi
}

trap cleanup ERR
