# Shotmesh — bản tải về cho macOS

Repo này **chỉ chứa file cài đặt**. Source code không nằm ở đây.

## Cài đặt

```bash
brew install --cask khiemk31/tap/shotmesh
```

Hoặc tải `.dmg` ở tab [Releases](../../releases) — chọn đúng chip:

| File | Máy |
|---|---|
| `Shotmesh-<ver>-arm64.dmg` | Apple Silicon (M1/M2/M3/M4) |
| `Shotmesh-<ver>.dmg` | Intel |

Nếu tải `.dmg` trực tiếp, sau khi kéo app vào `/Applications` chạy một lần:

```bash
xattr -dr com.apple.quarantine /Applications/Shotmesh.app
```

Bước này cần vì bản dev preview chưa ký Developer ID / notarize. Cài qua Homebrew thì tự động, không cần chạy tay.
