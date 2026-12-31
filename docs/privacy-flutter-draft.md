# Çetele - Tally Night Gizlilik Politikası — TASLAK (Flutter / hesaplı sürüm)

> TASLAK: Yayınlanmadı. Flutter sürümü Play'e çıkmadan önce bu metin
> `https://ajannager-boop.github.io/Cetele-Tally-Night/privacy.html`
> adresindeki mevcut (offline Android) metnin yerine konmalı ve uygulama
> içi bağlantının aynı adresi gösterdiği doğrulanmalı. Ocak 2027 üretim
> başvurusu Android 1.0.2 ile, eski metinle yapılır; bu taslak o başvuruda
> kullanılmaz.
> Son güncelleme: [yayın tarihinde doldurulacak]
> Geliştirici: Ercan Ilman (Nager Labs), Eindhoven, Hollanda
> İletişim: ajannager@gmail.com

## Özet

Çetele hesapsız, tamamen çevrimdışı kullanılabilir; bu durumda verileriniz
yalnız cihazınızda kalır. İsterseniz Google hesabınızla giriş yapıp oyun
kayıtlarınızı buluta senkronlayabilir ve başka kullanıcıları oyunlarınıza
etiketleyebilirsiniz. Reklam, analitik ve izleme yoktur; verileriniz
satılmaz ve pazarlama amacıyla paylaşılmaz.

## Hesapsız kullanım

Oyuncu adları, oyunlar, skorlar ve ayarlar yalnızca cihazınızda saklanır,
bize gönderilmez. Tek istisna, sizin isteğinizle gönderdiğiniz geri
bildirimdir (aşağıda).

## Google hesabı (isteğe bağlı)

Giriş yaparsanız Google'dan adınız, e-posta adresiniz ve profil fotoğrafı
bağlantınız alınır (Firebase Authentication üzerinden). E-posta adresiniz
diğer kullanıcılara gösterilmez ve arama sonuçlarında yer almaz. Hesabınız
için seçtiğiniz kullanıcı adı (@kullaniciadi), görünen adınız ve CT kodunuz,
diğer kullanıcıların sizi bulup etiketleyebilmesi için herkese açık profil
olarak saklanır; aranabilirliği ayarlardan kapatabilirsiniz.

## Bulut senkronu

Giriş yaptığınızda oyuncu listeniz, oyunlarınız, eller, skorlar, cezalar ve
özel oyun/seri tanımlarınız Google Firebase (Cloud Firestore) üzerinde,
yalnız sizin hesabınıza ait alanda saklanır ve cihazlarınız arasında
senkronlanır. Ayarlarınız senkronlanmaz, cihazda kalır. Aktarım HTTPS ile
şifrelidir.

## Etiketleme ve paylaşım

Bir oyuncuyu kayıtlı bir kullanıcıya bağlayıp paylaşım açıkken oyun
başlatırsanız, etiketlenen kişi kabul ettikten sonra oyunun skorlarını
salt-okunur olarak canlı ve oyun bitince final tablosuyla görebilir; skor
giremez. Kabul etmeden önce yalnızca oyun türü, oyun sahibi ve tarih
görünür. Paylaşımı kapatabilir, etiketi kaldırabilir, bir kullanıcıyı
engelleyebilir veya etiketlenmeyi tamamen kapatabilirsiniz.

## Geri bildirim

"Öneri ve Şikayetler" ekranından gönderirseniz kategori, isteğe bağlı ad,
mesajınız ve teknik bilgi (uygulama sürümü, işletim sistemi sürümü, cihaz
modeli, dil) Formspree üzerinden HTTPS ile bize iletilir; iletim sırasında
IP adresiniz teknik olarak Formspree'ye ulaşır.

## Saklama ve silme

- Cihazdaki veriyi uygulama içinden, Android ayarlarından veya uygulamayı
  kaldırarak silebilirsiniz.
- Hesabınızı uygulama içinden silebilirsiniz: bulut kayıtlarınız, kullanıcı
  adınız ve CT kodunuz silinir. Başka kullanıcıların oyunlarında etiketli
  olduğunuz kayıtlar, o oyunların sahibinin kaydı olarak kalabilir ancak
  hesabınızla bağlantısı kaldırılır. [DOĞRULA: silme akışının etiketli
  oyunlardaki davranışı yayın öncesi canlı testle teyit edilmeli.]
- Geri bildirim silme talebini yukarıdaki iletişim adresine yazabilirsiniz.

## Çocuklar

Uygulama çocuklara yönelik değildir.

## Değişiklikler

Bu politika değişirse güncel metin aynı adreste yayınlanır.

---

# Privacy Policy — DRAFT (English)

> DRAFT: Not published. Replace the current offline-Android text at the
> privacy URL before the Flutter release ships.

Çetele works fully offline without an account; your data then stays on your
device. Optionally, you can sign in with Google to sync your game records to
the cloud (Firebase Authentication / Cloud Firestore) and tag other users
into your games. Sign-in provides your name, email address and profile photo
link; your email is never shown to other users. Your chosen username,
display name and CT code form a public profile so others can find and tag
you; searchability can be turned off. Synced data: players, games, hands,
scores, penalties and custom game/series definitions. Settings are not
synced. Tagged users who accept can view scores read-only, live and as a
final table; before acceptance they see only game type, owner and date. No
ads, analytics or tracking; data is never sold. Feedback you choose to send
(category, optional name, message, app/OS version, device model, language)
is delivered via Formspree over HTTPS. You can delete local data in the app
or by uninstalling, and delete your account (including cloud records,
username and CT code) inside the app. Contact: Ercan Ilman (Nager Labs),
Eindhoven, Netherlands — ajannager@gmail.com.
