% Dataset içinden Pozisyon ve Hız kanallarını al
p0 = run_Coulomb0.getElement(1).Values;
p1 = run_Coulomb0018.getElement(1).Values;
p2 = run_AllFriction.getElement(1).Values;

v0 = run_Coulomb0.getElement(2).Values;
v1 = run_Coulomb0018.getElement(2).Values;
v2 = run_AllFriction.getElement(2).Values;

% Pozisyon grafiği
figure
hP0 = plot(p0.Time, p0.Data, '--'); hold on
hP1 = plot(p1.Time, p1.Data, '-');
hP2 = plot(p2.Time, p2.Data, ':');
grid on
xlabel('Zaman (s)')
ylabel('Pozisyon (rad)')
legend('Slave, sürtünmesiz', 'Master, sürtünmesiz', ...
       'Slave, Coulomb 0.018', 'Master, Coulomb 0.018', ...
       'Slave, Stribeck + Coulomb + viskoz', ...
       'Master, Stribeck + Coulomb + viskoz')

for h = [hP0(:); hP1(:); hP2(:)]'
    x = h.XData;
    y = h.YData;
    valid = isfinite(x) & isfinite(y);
    validIdx = find(valid);
    [maxValue, maxIdx] = max(y(valid));
    [minValue, minIdx] = min(y(valid));
    maxIdx = validIdx(maxIdx);
    minIdx = validIdx(minIdx);
    plot(x(maxIdx), maxValue, '^', 'Color', h.Color, ...
         'MarkerFaceColor', h.Color, 'HandleVisibility', 'off')
    text(x(maxIdx), maxValue, sprintf(' Max: %.3g', maxValue), ...
         'Color', h.Color, 'FontSize', 8, 'VerticalAlignment', 'bottom')
    plot(x(minIdx), minValue, 'v', 'Color', h.Color, ...
         'MarkerFaceColor', h.Color, 'HandleVisibility', 'off')
    text(x(minIdx), minValue, sprintf(' Min: %.3g', minValue), ...
         'Color', h.Color, 'FontSize', 8, 'VerticalAlignment', 'top')
end

% Hız grafiği
figure
hV0 = plot(v0.Time, v0.Data, '--'); hold on
hV1 = plot(v1.Time, v1.Data, '-');
hV2 = plot(v2.Time, v2.Data, ':');
grid on
xlabel('Zaman (s)')
ylabel('Hız (rad/s)')
legend('Slave, sürtünmesiz', 'Master, sürtünmesiz', ...
       'Slave, Coulomb 0.018', 'Master, Coulomb 0.018', ...
       'Slave, Stribeck + Coulomb + viskoz', ...
       'Master, Stribeck + Coulomb + viskoz')

for h = [hV0(:); hV1(:); hV2(:)]'
    x = h.XData;
    y = h.YData;
    valid = isfinite(x) & isfinite(y);
    validIdx = find(valid);
    [maxValue, maxIdx] = max(y(valid));
    [minValue, minIdx] = min(y(valid));
    maxIdx = validIdx(maxIdx);
    minIdx = validIdx(minIdx);
    plot(x(maxIdx), maxValue, '^', 'Color', h.Color, ...
         'MarkerFaceColor', h.Color, 'HandleVisibility', 'off')
    text(x(maxIdx), maxValue, sprintf(' Max: %.3g', maxValue), ...
         'Color', h.Color, 'FontSize', 8, 'VerticalAlignment', 'bottom')
    plot(x(minIdx), minValue, 'v', 'Color', h.Color, ...
         'MarkerFaceColor', h.Color, 'HandleVisibility', 'off')
    text(x(minIdx), minValue, sprintf(' Min: %.3g', minValue), ...
         'Color', h.Color, 'FontSize', 8, 'VerticalAlignment', 'top')
end