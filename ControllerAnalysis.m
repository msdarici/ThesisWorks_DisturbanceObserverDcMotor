%% Kaskat kontrolcu bant genisligi taramasi
% Akim hedefi sabit tutulur.
% Hiz ve pozisyon hedefleri ic cevrim / dis cevrim oranlariyla olusturulur.
% Bu lineer analiz surtunme, doyum, gecikme ve Simulink temas dinamiklerini icermez.

%% Bode frekans araliklari
% Frekans vektoru rad/s olarak hesaplanir; grafiklerde Hz gosterilir.
fSweep_Hz = { ...
    logspace(-1, 5, 2000), ...  % Akim: 0.1 Hz - 100 kHz
    logspace(-2, 4, 2000), ...  % Hiz: 0.01 Hz - 10 kHz
    logspace(-3, 3, 2000)};     % Pozisyon: 0.001 Hz - 1 kHz

%% Tarama ayarlari
fAkim_Hedef_Hz = 5000;
oranlar = [5 10 20];

% 9 oran kombinasyonu
[oranAkimHizGrid, oranHizPozGrid] = ndgrid(oranlar, oranlar);
oranAkimHiz = oranAkimHizGrid(:);
oranHizPoz = oranHizPozGrid(:);

% Mevcut 1 Hz pozisyon ayarini referans olarak ekle:
% 5000 / 500 / 1 Hz -> oranlar 10 ve 500
oranAkimHiz = [10; oranAkimHiz];
oranHizPoz = [500; oranHizPoz];

nKosul = numel(oranAkimHiz);
isimCevrim = {'Akim', 'Hiz', 'Pozisyon'};
s = tf('s');

%% Bitkiler
P_akim = tf(1, [M1.Ls M1.Rs]);
P_hiz = tf(G1.N, [Joint1.J Joint1.B]);

%% Sonuclari saklamak icin alanlar
L = cell(nKosul, 3);
T = cell(nKosul, 3);

kosulAdi = strings(nKosul, 1);
hedefHz = zeros(nKosul, 3);
gercekKesisimHz = NaN(nKosul, 3);
fazMarjiDeg = NaN(nKosul, 3);
kazancMarji_dB = NaN(nKosul, 3);
kapaliCevrimBW_Hz = NaN(nKosul, 3);
yukselme_s = NaN(nKosul, 3);
yerlesme_s = NaN(nKosul, 3);
tasma_pct = NaN(nKosul, 3);

%% Her oran kombinasyonu icin cevrimleri kur ve analiz et
for k = 1:nKosul

    oranIH = oranAkimHiz(k);
    oranHP = oranHizPoz(k);

    fHiz_Hedef_Hz = fAkim_Hedef_Hz / oranIH;
    fPoz_Hedef_Hz = fHiz_Hedef_Hz / oranHP;

    hedefHz(k,:) = [fAkim_Hedef_Hz, fHiz_Hedef_Hz, fPoz_Hedef_Hz];

    if k == 1
        kosulAdi(k) = "Referans 5000/500/1 Hz";
    else
        kosulAdi(k) = sprintf('Oran akim/hiz=%g, hiz/poz=%g', oranIH, oranHP);
    end

    %% Akim kontrolcusu
    kontrolculer.akim.wc = 2*pi*fAkim_Hedef_Hz;
    kontrolculer.akim.Kp = M1.Ls * kontrolculer.akim.wc;
    kontrolculer.akim.Ki = kontrolculer.akim.Kp * M1.Rs / M1.Ls;
    kontrolculer.akim.Kd = 0;
    kontrolculer.akim.Kaw = 0;

    C_akim = tf( ...
        [kontrolculer.akim.Kp kontrolculer.akim.Ki], ...
        [1 0]);

    L{k,1} = C_akim * P_akim;
    T{k,1} = feedback(L{k,1}, 1);

    %% Hiz kontrolcusu
    kontrolculer.hiz.wc = 2*pi*fHiz_Hedef_Hz;
    kontrolculer.hiz.Kp = Joint1.J * kontrolculer.hiz.wc / G1.N;
    kontrolculer.hiz.Ki = kontrolculer.hiz.Kp * Joint1.B / Joint1.J;
    kontrolculer.hiz.Kd = 0;
    kontrolculer.hiz.Kaw = 0;

    C_hiz = tf( ...
        [kontrolculer.hiz.Kp kontrolculer.hiz.Ki], ...
        [1 0]);

    L{k,2} = C_hiz * P_hiz;
    T{k,2} = feedback(L{k,2}, 1);

    %% Pozisyon kontrolcusu
    kontrolculer.poz.wc = 2*pi*fPoz_Hedef_Hz;
    kontrolculer.poz.Kp = kontrolculer.poz.wc;
    kontrolculer.poz.Ki = 0;
    kontrolculer.poz.Kd = 0;
    kontrolculer.poz.Kaw = 0;

    C_poz = tf(kontrolculer.poz.Kp, 1);

    % Pozisyon cevrimi, kapali hiz cevrimi ve hizdan pozisyona integratoru gorur.
    P_poz = T{k,2} * tf(1, [1 0]);

    L{k,3} = C_poz * P_poz;
    T{k,3} = feedback(L{k,3}, 1);

    %% Sayisal performans olcumleri
    for q = 1:3
        [gm, pm, ~, wcp] = margin(L{k,q});

        if ~isempty(wcp) && isfinite(wcp(1))
            gercekKesisimHz(k,q) = wcp(1) / (2*pi);
        end

        if ~isempty(pm)
            fazMarjiDeg(k,q) = pm(1);
        end

        if ~isempty(gm) && gm(1) > 0
            kazancMarji_dB(k,q) = 20*log10(gm(1));
        end

        try
            kapaliCevrimBW_Hz(k,q) = bandwidth(T{k,q}) / (2*pi);
            stepBilgi = stepinfo(T{k,q});

            yukselme_s(k,q) = stepBilgi.RiseTime;
            yerlesme_s(k,q) = stepBilgi.SettlingTime;
            tasma_pct(k,q) = stepBilgi.Overshoot;
        catch
            % Olcum tanimsizsa NaN olarak kalir.
        end
    end
end
%% Daha okunakli sekmeli grafikler
fig = figure( ...
    'Name', 'Kontrolcu taramasi', ...
    'Position', [80 80 1450 900]);

anaSekmeler = uitabgroup(fig);

%% AKIM: hedef sabit oldugu icin tek egri
sekmeAkim = uitab(anaSekmeler, 'Title', 'Akim');
duzenAkim = tiledlayout(sekmeAkim, 2, 1, ...
    'TileSpacing', 'compact', 'Padding', 'compact');

f = fSweep_Hz{1};
w = 2*pi*f;

ax = nexttile(duzenAkim);
[mag, faz] = bode(L{1,1}, w);

semilogx(ax, f, 20*log10(squeeze(mag)));
grid(ax, 'on');
yline(ax, 0, 'k:');
title(ax, 'Akim acik cevrim genligi - sabit hedef 5000 Hz');
xlabel(ax, 'Frekans (Hz)');
ylabel(ax, 'Genlik (dB)');

ax = nexttile(duzenAkim);
semilogx(ax, f, squeeze(faz));
grid(ax, 'on');
yline(ax, -180, 'k:');
title(ax, 'Akim acik cevrim fazi');
xlabel(ax, 'Frekans (Hz)');
ylabel(ax, 'Faz (derece)');

%% HIZ: sadece uc farkli akim/hiz orani var
sekmeHiz = uitab(anaSekmeler, 'Title', 'Hiz');
duzenHiz = tiledlayout(sekmeHiz, 2, 1, ...
    'TileSpacing', 'compact', 'Padding', 'compact');

oranlar = [5 10 20];
indeksHiz = zeros(size(oranlar));

for j = 1:numel(oranlar)
    indeksHiz(j) = find( ...
        oranAkimHiz == oranlar(j) & oranHizPoz <= 20, 1);
end

f = fSweep_Hz{2};
w = 2*pi*f;

axGenlik = nexttile(duzenHiz);
hold(axGenlik, 'on');
grid(axGenlik, 'on');

for j = 1:numel(oranlar)
    k = indeksHiz(j);
    [mag, ~] = bode(L{k,2}, w);

    semilogx(axGenlik, f, 20*log10(squeeze(mag)), ...
        'DisplayName', sprintf('Hedef %.0f Hz', hedefHz(k,2)));
end

yline(axGenlik, 0, 'k:');
title(axGenlik, 'Hiz acik cevrim genligi');
xlabel(axGenlik, 'Frekans (Hz)');
ylabel(axGenlik, 'Genlik (dB)');
legend(axGenlik, 'Location', 'best');

axFaz = nexttile(duzenHiz);
hold(axFaz, 'on');
grid(axFaz, 'on');

for j = 1:numel(oranlar)
    k = indeksHiz(j);
    [~, faz] = bode(L{k,2}, w);

    semilogx(axFaz, f, squeeze(faz), ...
        'DisplayName', sprintf('Hedef %.0f Hz', hedefHz(k,2)));
end

yline(axFaz, -180, 'k:');
title(axFaz, 'Hiz acik cevrim fazi');
xlabel(axFaz, 'Frekans (Hz)');
ylabel(axFaz, 'Faz (derece)');
legend(axFaz, 'Location', 'best');

%% POZISYON: ic cevrim oranlarina gore alt sekmeler
sekmePoz = uitab(anaSekmeler, 'Title', 'Pozisyon');
pozisyonSekmeleri = uitabgroup(sekmePoz, 'Position', [0 0 1 1]);

f = fSweep_Hz{3};
w = 2*pi*f;

for j = 1:numel(oranlar)
    r = oranlar(j);
    sekme = uitab(pozisyonSekmeleri, ...
        'Title', sprintf('Akim:Hiz = %g', r));

    duzen = tiledlayout(sekme, 2, 1, ...
        'TileSpacing', 'compact', 'Padding', 'compact');

    adaylar = find(oranAkimHiz == r & oranHizPoz <= 20);

    axGenlik = nexttile(duzen);
    hold(axGenlik, 'on');
    grid(axGenlik, 'on');

    for m = 1:numel(adaylar)
        k = adaylar(m);
        [mag, ~] = bode(L{k,3}, w);

        semilogx(axGenlik, f, 20*log10(squeeze(mag)), ...
            'DisplayName', sprintf('Hiz:poz=%g, poz hedef %.1f Hz', ...
            oranHizPoz(k), hedefHz(k,3)));
    end

    yline(axGenlik, 0, 'k:');
    title(axGenlik, sprintf('Pozisyon acik cevrim genligi, akim:hiz=%g', r));
    xlabel(axGenlik, 'Frekans (Hz)');
    ylabel(axGenlik, 'Genlik (dB)');
    legend(axGenlik, 'Location', 'best');

    axFaz = nexttile(duzen);
    hold(axFaz, 'on');
    grid(axFaz, 'on');

    for m = 1:numel(adaylar)
        k = adaylar(m);
        [~, faz] = bode(L{k,3}, w);

        semilogx(axFaz, f, squeeze(faz), ...
            'DisplayName', sprintf('Hiz:poz=%g, poz hedef %.1f Hz', ...
            oranHizPoz(k), hedefHz(k,3)));
    end

    yline(axFaz, -180, 'k:');
    title(axFaz, 'Pozisyon acik cevrim fazi');
    xlabel(axFaz, 'Frekans (Hz)');
    ylabel(axFaz, 'Faz (derece)');
    legend(axFaz, 'Location', 'best');
end

%% Mevcut 1 Hz pozisyon ayarini ayri referans sekmesi olarak goster
sekmeRef = uitab(pozisyonSekmeleri, 'Title', 'Referans 1 Hz');
duzenRef = tiledlayout(sekmeRef, 2, 1, ...
    'TileSpacing', 'compact', 'Padding', 'compact');

k = 1;
f = fSweep_Hz{3};
w = 2*pi*f;

ax = nexttile(duzenRef);
[mag, faz] = bode(L{k,3}, w);

semilogx(ax, f, 20*log10(squeeze(mag)));
grid(ax, 'on');
yline(ax, 0, 'k:');
title(ax, 'Referans pozisyon acik cevrim genligi - 1 Hz');
xlabel(ax, 'Frekans (Hz)');
ylabel(ax, 'Genlik (dB)');

ax = nexttile(duzenRef);
semilogx(ax, f, squeeze(faz));
grid(ax, 'on');
yline(ax, -180, 'k:');
title(ax, 'Referans pozisyon acik cevrim fazi');
xlabel(ax, 'Frekans (Hz)');
ylabel(ax, 'Faz (derece)');

%% Notion tablosu icin sayisal ozet
sonuclar = table( ...
    kosulAdi, oranAkimHiz, oranHizPoz, ...
    hedefHz(:,1), hedefHz(:,2), hedefHz(:,3), ...
    gercekKesisimHz(:,1), gercekKesisimHz(:,2), gercekKesisimHz(:,3), ...
    fazMarjiDeg(:,1), fazMarjiDeg(:,2), fazMarjiDeg(:,3), ...
    kazancMarji_dB(:,1), kazancMarji_dB(:,2), kazancMarji_dB(:,3), ...
    kapaliCevrimBW_Hz(:,1), kapaliCevrimBW_Hz(:,2), kapaliCevrimBW_Hz(:,3), ...
    yukselme_s(:,1), yukselme_s(:,2), yukselme_s(:,3), ...
    yerlesme_s(:,1), yerlesme_s(:,2), yerlesme_s(:,3), ...
    tasma_pct(:,1), tasma_pct(:,2), tasma_pct(:,3), ...
    'VariableNames', { ...
    'Kosul', 'OranAkimHiz', 'OranHizPozisyon', ...
    'HedefAkim_Hz', 'HedefHiz_Hz', 'HedefPozisyon_Hz', ...
    'KesisimAkim_Hz', 'KesisimHiz_Hz', 'KesisimPozisyon_Hz', ...
    'FazMarjiAkim_deg', 'FazMarjiHiz_deg', 'FazMarjiPozisyon_deg', ...
    'KazancMarjiAkim_dB', 'KazancMarjiHiz_dB', 'KazancMarjiPozisyon_dB', ...
    'BWAkim_Hz', 'BWHiz_Hz', 'BWPozisyon_Hz', ...
    'YukselmeAkim_s', 'YukselmeHiz_s', 'YukselmePozisyon_s', ...
    'YerlesmeAkim_s', 'YerlesmeHiz_s', 'YerlesmePozisyon_s', ...
    'TasmaAkim_pct', 'TasmaHiz_pct', 'TasmaPozisyon_pct'});

disp(sonuclar);
writetable(sonuclar, 'controller_sweep_summary.csv');