# Shotmesh cho macOS

Repo này **chỉ chứa file cài đặt**. Source code không nằm ở đây.

## Cài bằng một lệnh

Tự nhận chip Apple Silicon (M1/M2/M3/M4) hoặc Intel, tải đúng bản, cài vào `/Applications`:

```bash
curl -fsSL https://raw.githubusercontent.com/khiemk31/shotmesh-releases/main/install.sh | bash
```

## Hoặc qua Homebrew

```bash
brew trust khiemk31/tap
brew install --cask khiemk31/tap/shotmesh
```

Cần `brew trust` vì Homebrew 6 chặn tap bên thứ ba cho tới khi bạn cho phép.

## Hoặc tải .dmg tay

Vào [Releases](../../releases), chọn đúng chip:

| File | Máy |
|---|---|
| `Shotmesh-<ver>-arm64.dmg` | Apple Silicon (M1/M2/M3/M4) |
| `Shotmesh-<ver>.dmg` | Intel |

Sau khi kéo app vào `/Applications`, chạy một lần:

```bash
xattr -dr com.apple.quarantine /Applications/Shotmesh.app
```

Bước này cần vì bản dev preview chưa ký Developer ID / notarize (cần tài khoản Apple Developer 99 USD/năm). Cài bằng lệnh `curl` hoặc Homebrew ở trên thì tự động, không phải chạy tay.
