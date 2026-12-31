# Çetele — Play Console Data Safety TASLAK (Flutter / hesaplı sürüm)

> TASLAK: Flutter sürümü (1.1.0+) Play'e çıkmadan önce Console'da bu
> cevaplarla güncellenmeli. Ocak 2027 üretim başvurusu Android 1.0.2 ile
> mevcut offline beyanlarla yapılır; bu taslak o başvuruda kullanılmaz.
> Göndermeden önce her cevabı Console'daki güncel açıklamayla karşılaştır.

## Veri akışı özeti

- Hesapsız kullanım: veri cihazda kalır, toplanmaz.
- İsteğe bağlı Google girişi: ad, e-posta, profil fotoğrafı bağlantısı
  (Firebase Auth); kullanıcı adı + görünen ad + CT kodu herkese açık profil.
- Bulut senkronu (Firestore): oyuncu adları, oyunlar, eller, skorlar,
  cezalar, özel oyun/seri tanımları; etiketlenen kullanıcı kabul ederse
  skorları salt-okunur görür.
- Geri bildirim (isteğe bağlı, Formspree): kategori, isteğe bağlı ad, mesaj,
  uygulama/OS sürümü, cihaz modeli, dil; IP teknik olarak iletilir.
- Reklam, analitik, izleme SDK'sı yok. Advertising ID kullanılmaz.

## Form cevapları (taslak)

**Veri topluyor musunuz?** Evet (hesap/senkron isteğe bağlı; geri bildirim
isteğe bağlı).

**Hesap oluşturma:** Evet — Google hesabıyla, isteğe bağlı. Hesap silme
uygulama içinden yapılır; silme talebi için gizlilik politikası URL'si
verilir.

| Kategori | Tür | Zorunlu mu | Amaç | Paylaşım |
|---|---|---|---|---|
| Kişisel bilgiler | E-posta adresi | Hesap açılırsa | Hesap yönetimi / uygulama işlevi | Hayır |
| Kişisel bilgiler | Ad (Google adı + görünen ad + kullanıcı adı) | Hesap açılırsa | Uygulama işlevi (profil/etiketleme) | Diğer kullanıcılara profil olarak görünür* |
| Kişisel bilgiler | Kullanıcı kimlikleri (uid, CT kodu) | Hesap açılırsa | Uygulama işlevi | CT kodu profilde görünür* |
| Fotoğraflar | Profil fotoğrafı (Google bağlantısı) | Hesap açılırsa | Uygulama işlevi | Diğer kullanıcılara görünür* |
| Uygulama etkinliği | Oyun kayıtları (oyuncu adları, skorlar) — "Diğer kullanıcı tarafından oluşturulan içerik" altında değerlendir | Senkron açıksa | Uygulama işlevi | Etiketlenen kabul ederse görür* |
| Mesajlar | Diğer uygulama içi mesajlar (geri bildirim) | İsteğe bağlı | Geliştirici iletişimi | Hayır (Formspree iletim) |
| Uygulama bilgisi | Tanılama (sürüm, model, dil — geri bildirimle) | İsteğe bağlı | Geliştirici iletişimi | Hayır |
| Cihaz/diğer kimlikler | IP adresi (Firebase/Formspree teknik iletim) | Bağlantıda otomatik | Uygulama işlevi | Hayır |

\* Play tanımında "paylaşma" üçüncü taraflara aktarımdır; kullanıcının
kendi isteğiyle başka kullanıcıya gösterilen profil/skor, formdaki güncel
açıklamaya göre işaretlenmeli — gönderimde doğrula.

**Aktarımda şifreleme:** Evet (HTTPS).
**Silme talebi:** Evet — uygulama içi hesap silme + iletişim adresi.
**Diğer kategoriler** (konum, finans, sağlık, rehber, takvim, ses, dosyalar,
web geçmişi): Toplanmıyor.

## Yayın öncesi kontrol listesi (Y1)

- [ ] Gizlilik metni taslağı yayınlanıp URL doğrulandı
- [ ] Data Safety bu taslakla güncellendi
- [ ] Mağaza metni "hesap isteğe bağlı, çevrimdışı çalışır, reklamsız"
- [ ] Android SHA-1/256 (debug + upload + Play App Signing) Firebase'de,
      güncel google-services.json repoda
- [ ] API anahtarı kısıtlamaları + App Check kararı
- [ ] İki hesaplı etiketleme + hesap silme canlı testi
- [ ] Sürüm 1.1.0+4 (versionCode 4 > kapalı test 3) imzalı AAB doğrulandı
