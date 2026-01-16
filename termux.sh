#!/data/data/com.termux/files/usr/bin/bash

set -e

PASSWORD="TrudneHaslo123!@#"
USER_NAME="$(whoami)"
SERVICE_DIR="$HOME/.termux/service/sshd"

echo "[1/6] Aktualizacja pakietów..."
pkg update -y
pkg upgrade -y

echo "[2/6] Instalacja wymaganych pakietów..."
pkg install -y \
  openssh \
  termux-api \
  termux-services \
  procps

echo "[3/6] Ustawianie hasła SSH..."
echo "${USER_NAME}:${PASSWORD}" | chpasswd

echo "[4/6] Tworzenie usługi sshd (termux-services)..."
mkdir -p "$SERVICE_DIR"

cat > "$SERVICE_DIR/run" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
exec sshd -D
EOF

chmod +x "$SERVICE_DIR/run"

echo "[5/6] Włączanie usługi sshd..."
sv-enable sshd

echo "[6/6] Status usługi:"
sv status sshd || true

echo
echo "=============================================="
echo " SSH SERVER GOTOWY"
echo " Port: 8022"
echo " User: $USER_NAME"
echo " Hasło: $PASSWORD"
echo "=============================================="
echo
echo "IP telefonu sprawdzisz poleceniem:"
echo "  ip addr show wlan0"
echo
echo "Połączenie z PC:"
echo "  ssh -p 8022 $USER_NAME@IP_TELEFONU"
echo
echo "UWAGA: nie wystawiaj SSH na publiczny internet!"
