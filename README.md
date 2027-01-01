# jiggler

Bilgisayar boştayken fareyi 1 piksel oynatıp geri getiren küçük bir terminal aracı. macOS'ta çalışır.

*A small terminal tool that moves the mouse 1 px and back while the computer is idle. This branch is for macOS.*

Başka sistem / other systems: [Linux](https://github.com/ServerCetin/jiggler/tree/main-linux), [Windows](https://github.com/ServerCetin/jiggler/tree/main-windows)

## Kurulum ve kullanım

```
git clone https://github.com/ServerCetin/jiggler.git
cd jiggler
```

| | Komut |
|---|---|
| Aç | `./jiggler-on` |
| Kapat | `./jiggler-off` |
| Durum | `./jiggler-status` |

Açtıktan sonra terminali kapatabilirsin, çalışmaya devam eder. Bilgisayar yeniden başlayınca kendiliğinden açılmaz.
Her yerden yalnız `jiggler-on` yazarak çalıştırmak için bu klasörü `PATH`'e ekle.

## Notlar

İlk açılışta derlenir; `swiftc` yoksa önce `xcode-select --install` çalıştır. Farenin oynaması için
*Ayarlar > Gizlilik ve Güvenlik > Erişilebilirlik* altında terminal uygulamana izin ver, sonra terminali kapatıp aç.

## Ayarlar

| Ortam değişkeni | Varsayılan | Anlamı |
|---|---|---|
| `JIGGLER_INTERVAL` | 30 | Kaç saniyede bir kontrol edilsin |
| `JIGGLER_IDLE` | 25 | Kaç saniye boşta kalınca fare oynasın |

Örnek: `JIGGLER_IDLE=60 ./jiggler-on`

## Kaldırma

`jiggler-off` çalıştır, klasörü sil. Kalan tek şey küçük bir durum klasörü: `~/.local/state/jiggler`.
