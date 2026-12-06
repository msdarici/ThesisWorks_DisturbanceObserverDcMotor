% Dataset içinden Pozisyon ve Hız kanallarını al
p0 = run_Coulomb0.getElement(1).Values;
p1 = run_Coulomb0018.getElement(1).Values;

v0 = run_Coulomb0.getElement(2).Values;
v1 = run_Coulomb0018.getElement(2).Values;

% Pozisyon grafiği
figure
plot(p0.Time, p0.Data, '--'); hold on
plot(p1.Time, p1.Data, '-');
grid on
xlabel('Zaman (s)')
ylabel('Pozisyon (rad)')
legend('Slave, sürtünmesiz', 'Master, sürtünmesiz', ...
       'Slave, Coulomb 0.018', 'Master, Coulomb 0.018')

% Hız grafiği
figure
plot(v0.Time, v0.Data, '--'); hold on
plot(v1.Time, v1.Data, '-');
grid on
xlabel('Zaman (s)')
ylabel('Hız (rad/s)')
legend('Slave, sürtünmesiz', 'Master, sürtünmesiz', ...
       'Slave, Coulomb 0.018', 'Master, Coulomb 0.018')