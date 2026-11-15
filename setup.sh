#!/bin/bash
# 1. آپدیت و نصب WireGuard
apt update && apt install wireguard openresolv iptables -y

# 2. تولید کلیدها
cd /etc/wireguard
wg genkey | tee private.key | wg pubkey > public.key
chmod 600 private.key public.key

# 3. ساخت کانفیگ (کلید عمومی گوشی خودت را جایگزین کن)
cat > wg0.conf <<EOF
[Interface]
Address = 10.8.0.1/24
ListenPort = 51820
PrivateKey = $(cat private.key)
PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE
SaveConfig = true

[Peer]
PublicKey = <OYXTrfpz7WRWuR92aSWMhLxTjQtWnqe+AlAs+dRxUEM=>
AllowedIPs = 10.8.0.2/32
PersistentKeepalive = 25
EOF

# 4. اجرای سرویس
wg-quick up wg0

# 5. خروج با کد موفقیت
exit 0
