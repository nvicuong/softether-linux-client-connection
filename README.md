# SoftEther VPN Linux Client Automation Toolkit

A set of linux **bash automation scripts** to install, configure, connect [SoftEther VPN Client](https://www.softether.org/), including:

## Prerequisites
Run `cat /proc/sys/net/ipv4/ip_forward`, make sure it returns `1`. If not, open `/etc/sysctl.conf`, uncomment `net.ipv4.ip_forward=1`, save and clode file. Run `sysctl -p`

## Install Softether VPN Client
```bash
mkdir ~/softether
```
Download [Softether VPN Client for Linux](https://www.softether-download.com/en.aspx?product=softether).
Example: `wget https://github.com/SoftEtherVPN/SoftEtherVPN_Stable/releases/download/v4.44-9807-rtm/softether-vpnclient-v4.44-9807-rtm-2025.04.16-linux-x64-64bit.tar.gz`
```bash
tar -xf softether-vpnclient-<version>.tar.gz -C ~/softether
```

## Configuration

Edit the `vpn_config` file before running any scripts:

```bash
# vpn_config
CLIENT_DIR=/home/bar/softether/vpnclient
NIC_NAME=nic1
VPN_SERVER_DOMAIN="mysoftether-server.example.com"
VPN_SERVER_PORT=443
USERNAME=foo
HUB=MyHub
```

## Usage

### Initialize SoftEther VPN Client
Build and prepare the client, create the virtual NIC and account configuration.
```bash
./setup-client.sh
```

### Connect to the VPN
Connect securely and automatically verify successful connection via logs.
```bash
./vpn-connect.sh.sh
```

### Disconnect from VPN
```bash
./vpn-disconnect.sh
```

### Cleanup VPN Configuration
```bash
./remove-client.sh
```
