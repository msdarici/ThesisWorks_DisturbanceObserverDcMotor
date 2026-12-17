%% Bode Plot Ayarlari
% Frekans vektörleri rad/s cinsinden verilir.
% Grafiklerde frekans ekseni Hz olarak gösterilir.
bodeSecenekleri = bodeoptions;
bodeSecenekleri.FreqUnits = 'Hz';
bodeSecenekleri.MagUnits = 'dB';
bodeSecenekleri.PhaseUnits = 'deg';
bodeSecenekleri.Grid = 'on';

%% Controller Struct
kontrolculer = struct();

%% Akim Kontrolcusu
% Elektriksel bitki: akim / gerilim
P_akim = tf(1, [M1.Ls M1.Rs]);

% Bitki kutbu: Rs/Ls
% PI kontrolcusu sifiri bu kutbu nominal olarak iptal edecek sekilde secilir.
kontrolculer.akim.wc = 5e3 * 2 * pi;  % 5000 Hz, rad/s
kontrolculer.akim.Kp = M1.Ls * kontrolculer.akim.wc;
kontrolculer.akim.Ki = kontrolculer.akim.Kp * M1.Rs / M1.Ls;
kontrolculer.akim.Kd = 0.0;
kontrolculer.akim.Kaw = 0.0;

C_akim = tf([kontrolculer.akim.Kp kontrolculer.akim.Ki], [1 0]);

% Acik ve kapali cevrim
L_akim = C_akim * P_akim;
T_akim = feedback(L_akim, 1);

% 0.1 Hz ile 100 kHz arasinda sik frekans orneklemesi
f_akim_Hz = logspace(-1, 5, 3000);
w_akim = 2 * pi * f_akim_Hz;

% figure('Name', 'Akim Bitkisi');
% bodeplot(P_akim, w_akim, bodeSecenekleri);
% title('Akim Bitkisi');
% 
% figure('Name', 'Akim Acik Cevrim');
% bodeplot(L_akim, w_akim, bodeSecenekleri);
% title('Akim Acik Cevrim: C_{akim} P_{akim}');
% 
% figure('Name', 'Akim Kapali Cevrim');
% bodeplot(T_akim, w_akim, bodeSecenekleri);
% title('Akim Kapali Cevrim');
% 
% [Gm_akim, Pm_akim, Wcg_akim, Wcp_akim] = margin(L_akim);
% fprintf('\nAkim cevrimi:\n');
% fprintf('  Faz marji       = %.2f derece\n', Pm_akim);
% fprintf('  Faz marji frek. = %.2f Hz\n', Wcp_akim / (2*pi));
% fprintf('  Hedef bant gen. = %.2f Hz\n', kontrolculer.akim.wc / (2*pi));

%% Hiz Kontrolcusu
% Mekanik bitki: motor torku / acisal hiz
P_hiz = tf(G1.N, [Joint1.J Joint1.B]);

% Bitki kutbu: B/J
% PI sifiri nominal olarak bu kutbu iptal edecek sekilde secilir.
kontrolculer.hiz.wc = 5e2 * 2 * pi;  % 500 Hz, rad/s
kontrolculer.hiz.Kp = Joint1.J * kontrolculer.hiz.wc / G1.N;
kontrolculer.hiz.Ki = kontrolculer.hiz.Kp * Joint1.B / Joint1.J;
kontrolculer.hiz.Kd = 0.0;
kontrolculer.hiz.Kaw = 0.0;

C_hiz = tf([kontrolculer.hiz.Kp kontrolculer.hiz.Ki], [1 0]);

% Acik ve kapali cevrim
L_hiz = C_hiz * P_hiz;
T_hiz = feedback(L_hiz, 1);

% 0.01 Hz ile 10 kHz arasinda sik frekans orneklemesi
f_hiz_Hz = logspace(-2, 4, 3000);
w_hiz = 2 * pi * f_hiz_Hz;

% figure('Name', 'Hiz Bitkisi');
% bodeplot(P_hiz, w_hiz, bodeSecenekleri);
% title('Hiz Bitkisi');
% 
% figure('Name', 'Hiz Acik Cevrim');
% bodeplot(L_hiz, w_hiz, bodeSecenekleri);
% title('Hiz Acik Cevrim: C_{hiz} P_{hiz}');
% 
% figure('Name', 'Hiz Kapali Cevrim');
% bodeplot(T_hiz, w_hiz, bodeSecenekleri);
% title('Hiz Kapali Cevrim');
% 
% [Gm_hiz, Pm_hiz, Wcg_hiz, Wcp_hiz] = margin(L_hiz);
% fprintf('\nHiz cevrimi:\n');
% fprintf('  Faz marji       = %.2f derece\n', Pm_hiz);
% fprintf('  Faz marji frek. = %.2f Hz\n', Wcp_hiz / (2*pi));
% fprintf('  Hedef bant gen. = %.2f Hz\n', kontrolculer.hiz.wc / (2*pi));

%% Pozisyon Kontrolcusu
kontrolculer.poz.wc = 50 * 2 * pi;  % 1 Hz, rad/s
kontrolculer.poz.Kp = kontrolculer.poz.wc;
kontrolculer.poz.Ki = 0.0;
kontrolculer.poz.Kd = 0.0;
kontrolculer.poz.Kaw = 0.0;

C_poz = tf(kontrolculer.poz.Kp, 1);

% Varsayim:
% Pozisyon kontrolcusu hiz referansi uretir ve kapali hiz cevrimi
% bu referansi takip eder. Hizdan pozisyona gecis integrator ile yapilir.
P_poz = T_hiz * tf(1, [1 0]);

L_poz = C_poz * P_poz;
T_poz = feedback(L_poz, 1);

% 0.001 Hz ile 1 kHz arasinda sik frekans orneklemesi
f_poz_Hz = logspace(-3, 3, 3000);
w_poz = 2 * pi * f_poz_Hz;

% figure('Name', 'Pozisyon Acik Cevrim');
% bodeplot(L_poz, w_poz, bodeSecenekleri);
% title('Pozisyon Acik Cevrim');
% 
% figure('Name', 'Pozisyon Kapali Cevrim');
% bodeplot(T_poz, w_poz, bodeSecenekleri);
% title('Pozisyon Kapali Cevrim');
% 
% [Gm_poz, Pm_poz, Wcg_poz, Wcp_poz] = margin(L_poz);
% fprintf('\nPozisyon cevrimi:\n');
% fprintf('  Faz marji       = %.2f derece\n', Pm_poz);
% fprintf('  Faz marji frek. = %.2f Hz\n', Wcp_poz / (2*pi));
% fprintf('  Hedef bant gen. = %.2f Hz\n', kontrolculer.poz.wc / (2*pi));