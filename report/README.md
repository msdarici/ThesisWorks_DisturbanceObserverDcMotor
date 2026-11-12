# Sunum raporu — 2026-11-01
Ana kaynak: main.tex. Derlenmiş çıktı: main.pdf.
Bölümler ayrı sections/ dosyalarında tutulur.

İçerik: güncel dikey eksen konvansiyonu, motor/link/dişli/sürtünme modülleri,
kademeli kontrol ve pole cancellation, küçük legendlı Bode, tek taraflı açısal duvar,
açı-hız tork tablosu, son deneydeki statik denge ve Simscape görsel alanları.

Simscape görselleri: son bölümde iki ayrılmış alan.
Final Scope görüntüsü: deney sonuçları bölümünde ayrılmış alan.
Yer tutucuları kendi ekran görüntülerinle değiştirebilirsin.

Görseller kaydedilmiş Model.slx alt sistemlerinden alındı; dosya değiştirilmedi.
Önceki gözlem tablosu açıkça
kullanıcının canlı Scope gözlemi olarak işaretlendi; yeniden simülasyon iddiası yok.
DOB/RFOB henüz uygulanmış değildir.
Eski sade modelin archive/ sonuçları sunum PDF'sine dahil edilmedi.

Bode grafiklerini yeniden üretmek:
MATLAB: addpath('report/work'); build_report_assets
Bu komut model dosyasını kaydetmez.

Güncel model daha sonra kaydedildi ve yeniden 12 s çalıştırıldı.
Yeni zaman grafikleri doğrudan Simulink sinyal kaydıdır.
Konum, hız, motor torku ve yük/engel torkları ayrı gösterilir.
Speed clamp ±2 rad/s, hız PI tork sınırı ±1.8/N Nm.
Zaman grafiği: figures/simulation_tracking.png.
Veri: figures/simulation_tracking.csv; tam kayıt: work/time_traces.mat.
Betik: work/export_time_traces.m. Model SLX kaydedilmez veya değiştirilmez.
