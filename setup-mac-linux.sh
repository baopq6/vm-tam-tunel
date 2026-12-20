#!/usr/bin/env bash
# Thiet lap truy cap server vm-tam qua Cloudflare Tunnel.
# Chay 1 lan duy nhat. Sau do vao server chi can go:  ssh vfilms
set -e

HOST_ALIAS="vfilms"
TUNNEL_HOST="vfilms.peeklab.dev"
SSH_USER="tam"

echo "==> [1/3] Cai cloudflared..."
if command -v cloudflared >/dev/null 2>&1; then
  echo "    cloudflared da co: $(cloudflared --version | head -1)"
else
  OS="$(uname -s)"; ARCH="$(uname -m)"
  if [ "$OS" = "Darwin" ]; then
    if command -v brew >/dev/null 2>&1; then
      brew install cloudflared
    else
      case "$ARCH" in
        arm64) U=https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-darwin-arm64.tgz ;;
        *)     U=https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-darwin-amd64.tgz ;;
      esac
      TMP="$(mktemp -d)"; curl -fsSL "$U" -o "$TMP/cf.tgz"; tar -xzf "$TMP/cf.tgz" -C "$TMP"
      sudo mv "$TMP/cloudflared" /usr/local/bin/cloudflared; sudo chmod +x /usr/local/bin/cloudflared
    fi
  else
    case "$ARCH" in
      x86_64|amd64) U=https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 ;;
      aarch64|arm64) U=https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-arm64 ;;
      *) echo "Kien truc la: $ARCH — tai thu cong tai https://github.com/cloudflare/cloudflared/releases"; exit 1 ;;
    esac
    sudo curl -fsSL "$U" -o /usr/local/bin/cloudflared; sudo chmod +x /usr/local/bin/cloudflared
  fi
  echo "    da cai: $(cloudflared --version | head -1)"
fi

echo "==> [2/3] Cau hinh SSH (~/.ssh/config)..."
mkdir -p ~/.ssh; chmod 700 ~/.ssh; touch ~/.ssh/config; chmod 600 ~/.ssh/config
if grep -qE "^Host[[:space:]]+$HOST_ALIAS\$" ~/.ssh/config; then
  echo "    Da co muc '$HOST_ALIAS' trong ~/.ssh/config — bo qua."
else
  CF="$(command -v cloudflared)"
  cat >> ~/.ssh/config <<CFG

Host $HOST_ALIAS
    HostName $TUNNEL_HOST
    User $SSH_USER
    ProxyCommand $CF access ssh --hostname %h
CFG
  echo "    Da them muc '$HOST_ALIAS'."
fi

echo "==> [3/3] Xong!"
echo
echo "    Tu gio vao server chi can go:   ssh $HOST_ALIAS"
echo "    (Dang nhap bang SSH key cua ban. User la '$SSH_USER', co quyen sudo.)"
