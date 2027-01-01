# jiggler

Bilgisayar boştayken fareyi 1 piksel oynatıp geri getiren küçük bir terminal aracı. Windows'ta çalışır.

*A small terminal tool that moves the mouse 1 px and back while the computer is idle. This branch is for Windows.*

Başka sistem / other systems: [macOS](https://github.com/ServerCetin/jiggler/tree/main-mac), [Linux](https://github.com/ServerCetin/jiggler/tree/main-linux)

## Kurulum ve kullanım

```
git clone -b main-windows https://github.com/ServerCetin/jiggler.git
cd jiggler
```

| | PowerShell ya da cmd |
|---|---|
| Aç | `.\jiggler-on.cmd` |
| Kapat | `.\jiggler-off.cmd` |
| Durum | `.\jiggler-status.cmd` |

Açtıktan sonra terminali kapatabilirsin, çalışmaya devam eder. Bilgisayar yeniden başlayınca kendiliğinden açılmaz.
Her yerden yalnız `jiggler-on` yazarak çalıştırmak için bu klasörü `PATH`'e ekle.

## Notlar

Kurulacak bir şey yok, Windows'un kendi PowerShell'ini kullanır. Git yoksa [ZIP olarak indirebilirsin](https://github.com/ServerCetin/jiggler/archive/refs/heads/main-windows.zip).

## Ayarlar

| Ortam değişkeni | Varsayılan | Anlamı |
|---|---|---|
| `JIGGLER_INTERVAL` | 30 | Kaç saniyede bir kontrol edilsin |
| `JIGGLER_IDLE` | 25 | Kaç saniye boşta kalınca fare oynasın |

Örnek, PowerShell'de: `$env:JIGGLER_IDLE=60; .\jiggler-on.cmd`

## Kaldırma

`jiggler-off` çalıştır, klasörü sil. Kalan tek şey küçük bir durum klasörü: `%LOCALAPPDATA%\jiggler`.
