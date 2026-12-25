# n8n Şef + Vekil A/B + Telegram Onay Kartı

Render üzerinde Docker + PostgreSQL ile çalışan 6 düğümlü **Telegram + n8n + Google AI Studio (Gemini API)** iş akışı kurulumu.

## Akış Düğümleri (`workflow.json`)
1. **Telegram Trigger** (`message`, `callback_query`)
2. **IF (Güvenlik Kilidi)** — sadece yetkili `ALLOWED_TELEGRAM_CHAT_ID` mesajlarını geçirir
3. **AI Agent — Şef** — görevi analiz eder, gizlilik/hasta verisi kontrolü yapar, vekillere talimat çıkarır
4. **AI Agent — Vekil A (Üretici)** — ilk taslağı ve dayanak noktalarını üretir
5. **AI Agent — Vekil B (Denetçi)** — eksik, çelişki ve riskleri tespit edip `GEÇER` / `REVİZE` Karar Kartı oluşturur
6. **Telegram (Onay Mesajı)** — Karar Kartı'nı **Onayla / Revize Et / İptal** butonlarıyla iletir

## Kurulum
- Bu depo hiçbir API anahtarı veya parola içermez.
- `start.sh`, Render'ın `PORT` ve `RENDER_EXTERNAL_HOSTNAME` değişkenlerini n8n için otomatik eşler ve ilk açılışta `workflow.json` dosyasını içe aktarır.
- Kurulum sonrası n8n arayüzünde ilk hesap oluşturulup **Telegram Bot** ve **Google AI Studio (Gemini)** kimlik bilgileri bağlandıktan sonra akış aktif edilir.
