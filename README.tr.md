# DibiVodka

[English documentation](README.md)

DibiVodka, [skuza-oss tarafından geliştirilen VODKA'nın](https://github.com/skuza-oss/vodka) bağımsız bir forkudur. Radeon ayarlarına, düşük sistem belleği kullanımına ve tekrarlanabilir performans ölçümüne odaklanır. Proje oyun dosyası dağıtmaz. Kendi oyun kopyandan aldığın dosyaları kullan.

## Arayüz dili

**Ayarlar → Oyun ve dosya yolları → Görünüm ve dil → Başlatıcı dili** bölümünden **Türkçe** veya **English** seç. Dil değişikliği arayüze hemen uygulanır. **Sistem varsayılanı**, Windows'un görüntüleme dilini izler.

## Radeon ve 8 GB RAM

- **Oyna → Hızlı ayarlar** bölümünde **Radeon 30 FPS profilini uygula** düğmesini seç. Bu profil Series S, FSR Dengeli, daha düşük doku ayrıntısı ve kapalı kare üretimi kullanır.
- 8 GB sınıfındaki sistemlerde eşzamanlı shader derlemesi ve boşta tutulan veri sayfaları sınırlanır. Shader hazırlığı daha uzun sürebilir. Windows disk belleği dosyasını sistem yönetiminde bırak.
- Sonuçları karşılaştırmak için iki derlemeyi aynı donanımda, aynı oyun kaydında ve aynı grafik ayarlarında ölç. FPS, P99 kare süresi, RAM kullanımı ve görüntü hatalarını birlikte değerlendir. [Ölçüm kılavuzu](docs/benchmark.md)

## Windows test paketi

Başarılı bir derlemenin test paketine [GitHub Actions](https://github.com/mcd4hell/dibivodka/actions/workflows/portable.yml) üzerinden ulaşabilirsin. Arşivi kendi klasörüne çıkar. Başlatıcının güncelleyicisi DibiVodka'nın GitHub sürümlerini kullanır.
