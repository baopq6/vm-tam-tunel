# Kết nối server vm-tam

Cài 1 lần, sau đó dùng `ssh vfilms`.

## Mac / Linux

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/baopq6/vm-tam-tunel/main/setup-mac-linux.sh)
```

## Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/baopq6/vm-tam-tunel/main/setup-windows.ps1 | iex
```

Windows: cài xong mở cửa sổ PowerShell mới.

## Vào server

```bash
ssh vfilms
```

User `tam`, có sudo. Login bằng SSH key.

## Copy file

```bash
scp ./file.zip vfilms:/home/tam/
scp vfilms:/home/tam/file.zip ./
```

## Lỗi hay gặp

- `cloudflared: command not found` → mở terminal mới.
- `Permission denied (publickey)` → key chưa được add, báo lại.
