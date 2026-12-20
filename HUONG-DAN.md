# Hướng dẫn truy cập server

Server dùng Cloudflare Tunnel, **không cần VPN, không cần IP/port**. Cài 1 lần, sau đó vào bằng `ssh vfilms`.

Điều kiện: bạn đã gửi **SSH public key** và key đó đã được thêm vào server (user `tam`).

---

## macOS / Linux

Mở Terminal, dán nguyên dòng này rồi Enter:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/baopq6/vm-tam-tunel/main/setup-mac-linux.sh)
```

## Windows

Mở **PowerShell**, dán dòng này:

```powershell
irm https://raw.githubusercontent.com/baopq6/vm-tam-tunel/main/setup-windows.ps1 | iex
```

> Cài xong, **mở một cửa sổ PowerShell mới** (để nhận PATH).

---

## Vào server

```bash
ssh vfilms
```

- User: `tam`, có quyền `sudo` (không cần mật khẩu).
- Đăng nhập bằng SSH key của bạn.
- Server chạy Ubuntu 26.04, 4 CPU / 8 GB RAM / 150 GB.

## Chép file lên/xuống

```bash
scp ./file-cua-ban.zip vfilms:/home/tam/     # tải lên
scp vfilms:/home/tam/ketqua.zip ./           # tải về
```

## Gặp lỗi?

- `command not found: cloudflared` → mở cửa sổ Terminal/PowerShell mới.
- `Permission denied (publickey)` → key của bạn chưa được thêm, báo lại quản trị.
