%% ========================================================================
%  BTL EE4331 - DE 35: BOOST PFC DUNG BO BU LOAI 2 (NHOM 7)
%  Buoc 3: Tong hop bo bu loai 2 cho vong dong & vong ap (Bode truc Hz)
%  ========================================================================
clear; clc; close all;

%% 1. THONG SO DA CHOT (BUOC 1 & BUOC 2)
Us_rms = 220;                       % Dien ap luoi danh dinh (Vrms)
Vo     = 400;                       % Dien ap dau ra DC (V)
Po     = 1000;                      % Cong suat dinh muc (W)
fs     = 100e3;                     % Tan so dong cat (Hz)
L      = 1.0e-3;                    % Cuon cam (H)
C      = 820e-6;                    % Tu dau ra (F)
R      = Vo^2 / Po;                 % Tai tuong duong (160 Ohm)

s  = tf('s');
wp = 2 / (R * C);                   % Tan so goc cuc cua G_vi (rad/s)

G_id = Vo / (s * L);                            % Doi tuong vong dong [A]
G_vi = (Us_rms / Vo) * (R / 2) / (1 + s / wp);  % Doi tuong vong ap [V/A]

%% 2. TONG HOP BO BU LOAI 2 CHO VONG DONG & VONG AP
fci = 10e3;     PMi = 60;           % Thiet ke vong dong (dong bo ECEN 5807 Design #2: fs/10)
fcv = 15;       PMv = 45;           % Thiet ke vong ap

ci = design_type2(G_id, fci, PMi);
cv = design_type2(G_vi, fcv, PMv);

G_ho_i = ci.Gc * G_id;              % Vong ho dong dien
G_ho_v = cv.Gc * G_vi;              % Vong ho dien ap

% Do du tru bien/pha bang margin() cho ca truoc & sau bu
[Gm_id0, Pm_id0, Wcg_id0, Wcp_id0] = margin(G_id);
[Gm_i,   Pm_i,   Wcg_i,   Wcp_i]   = margin(G_ho_i);
[Gm_vi0, Pm_vi0, Wcg_vi0, Wcp_vi0] = margin(G_vi);
[Gm_v,   Pm_v,   Wcg_v,   Wcp_v]   = margin(G_ho_v);

% Kiem chung so hoc voi ket qua tinh tay
assert(abs(ci.fz - 2679.5) < 2,     'Sai fz vong dong!');
assert(abs(ci.fp - 37320.5) < 20,   'Sai fp vong dong!');
assert(abs(ci.Kc - 2644.6) < 5,     'Sai Kc vong dong!');
assert(abs(Pm_i - 60) < 0.1,        'Sai PM vong dong!');
assert(abs(Wcp_i/(2*pi) - 10e3) < 10, 'Sai tan so cat fci!');

assert(abs(cv.fz - 7.674) < 0.05,   'Sai fz vong ap!');
assert(abs(cv.fp - 29.32) < 0.1,    'Sai fp vong ap!');
assert(abs(cv.Kc - 6.863) < 0.05,   'Sai Kc vong ap!');
assert(abs(Pm_v - 45) < 0.1,        'Sai PM vong ap!');
assert(abs(Wcp_v/(2*pi) - 15) < 0.1,'Sai tan so cat fcv!');

% Do loi loc nhieu bo tro
[mag_ci_fs,  ~] = bode(ci.Gc, 2*pi*fs);     mag_ci_fs  = squeeze(mag_ci_fs);
[mag_cv_100, ~] = bode(cv.Gc, 2*pi*100);    mag_cv_100 = squeeze(mag_cv_100);

% In bang tom tat ra console
fprintf('=== TONG HOP BO BU LOAI 2 (VONG DONG & VONG AP) ===\n');
fprintf('[Vong dong] fci = %.1f kHz, PMi = %.1f deg\n', fci/1e3, PMi);
fprintf('  |G_id(j*wc)| = %.4f, angle = %.2f deg, theta_PD = %.2f deg, k = %.4f\n', ...
    ci.mag_p, ci.ph_p, ci.theta_PD, ci.k);
fprintf('  fz = %.2f Hz (%.2f kHz), fp = %.2f Hz (%.2f kHz)\n', ...
    ci.fz, ci.fz/1e3, ci.fp, ci.fp/1e3);
fprintf('  |G_c1i| = %.4e s, Kc = %.2f\n', ci.mag_c1, ci.Kc);
fprintf('  Truoc bu: fc = %.2f kHz, PM = %.2f deg, GM = %s\n', ...
    Wcp_id0/(2*pi*1e3), Pm_id0, format_gm(Gm_id0, Wcg_id0));
fprintf('  Sau bu  : fc = %.2f kHz, PM = %.2f deg, GM = %s\n', ...
    Wcp_i/(2*pi*1e3), Pm_i, format_gm(Gm_i, Wcg_i));
fprintf('  Loc nhieu @ 100 kHz: |G_ci(100 kHz)| = %.4f (%.2f dB)\n\n', ...
    mag_ci_fs, 20*log10(mag_ci_fs));

fprintf('[Vong ap]   fcv = %.1f Hz, PMv = %.1f deg\n', fcv, PMv);
fprintf('  |G_vi(j*wc)| = %.4f, angle = %.2f deg, theta_PD = %.2f deg, k = %.4f\n', ...
    cv.mag_p, cv.ph_p, cv.theta_PD, cv.k);
fprintf('  fz = %.2f Hz, fp = %.2f Hz\n', cv.fz, cv.fp);
fprintf('  |G_c1v| = %.6f s, Kc = %.4f\n', cv.mag_c1, cv.Kc);
fprintf('  Truoc bu: fc = %.2f Hz, PM = %.2f deg, GM = %s\n', ...
    Wcp_vi0/(2*pi), Pm_vi0, format_gm(Gm_vi0, Wcg_vi0));
fprintf('  Sau bu  : fc = %.2f Hz, PM = %.2f deg, GM = %s\n', ...
    Wcp_v/(2*pi), Pm_v, format_gm(Gm_v, Wcg_v));
fprintf('  Loc gon @ 100 Hz   : |G_cv(100 Hz)| = %.4f (%.2f dB)\n', ...
    mag_cv_100, 20*log10(mag_cv_100));

%% 3. VE & XUAT 2 DO THI BODE TRUC Hz (SO SANH KHONG BU VS. CO BU, 300 DPI)
fig_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

% --- Hinh 5: Bode vong dong (G_id vs G_ho_i) ---
f_i = logspace(2, 6, 1000);
[mag_i0, ph_i0] = bode(G_id,   2*pi*f_i);
[mag_i1, ph_i1] = bode(G_ho_i, 2*pi*f_i);
mag_i0_dB = 20*log10(squeeze(mag_i0)); ph_i0_deg = squeeze(ph_i0);
mag_i1_dB = 20*log10(squeeze(mag_i1)); ph_i1_deg = squeeze(ph_i1);

fig5 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 840 580]);

subplot(2, 1, 1);
semilogx(f_i, mag_i0_dB, '--b', 'LineWidth', 1.5); hold on; grid on; box on;
semilogx(f_i, mag_i1_dB, '-r',  'LineWidth', 1.9);
yline(0, ':k', 'LineWidth', 1.1);
plot(Wcp_id0/(2*pi), 0, 'bo', 'MarkerSize', 6, 'MarkerFaceColor', 'b');
plot(Wcp_i/(2*pi),   0, 'ro', 'MarkerSize', 7, 'MarkerFaceColor', 'r');
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
ylabel('Bien do [dB]'); ylim([-50 100]);
title('Bode vong dong: Khong bu G_{id}(s) vs. Co bu loai 2 G_{ci}(s)G_{id}(s)');
legend({'Khong bu G_{id}(s)', 'Co bu loai 2 G_{ci}(s)G_{id}(s)'}, ...
    'Location', 'northeast', 'FontSize', 9.5);

info_i = {sprintf('Truoc bu: f_c = %.1f kHz | PM = %.1f deg | GM = %s', ...
                  Wcp_id0/(2*pi*1e3), Pm_id0, format_gm(Gm_id0, Wcg_id0)), ...
          sprintf('Sau bu  : f_{ci} = %.1f kHz | PM = %.1f deg | GM = %s', ...
                  Wcp_i/(2*pi*1e3), Pm_i, format_gm(Gm_i, Wcg_i)), ...
          sprintf('f_z = %.2f kHz, f_p = %.2f kHz, K_{ci} = %.0f', ...
                  ci.fz/1e3, ci.fp/1e3, ci.Kc)};
text(1.4e2, -30, info_i, 'FontSize', 9, 'BackgroundColor', 'w', ...
    'EdgeColor', [0.4 0.4 0.4], 'Margin', 4);

subplot(2, 1, 2);
semilogx(f_i, ph_i0_deg, '--b', 'LineWidth', 1.5); hold on; grid on; box on;
semilogx(f_i, ph_i1_deg, '-r',  'LineWidth', 1.9);
yline(-180, ':k', 'LineWidth', 1.1);
plot(Wcp_id0/(2*pi), -180 + Pm_id0, 'bo', 'MarkerSize', 6, 'MarkerFaceColor', 'b');
plot(Wcp_i/(2*pi),   -180 + Pm_i,   'ro', 'MarkerSize', 7, 'MarkerFaceColor', 'r');
xline(Wcp_i/(2*pi), '--r', 'LineWidth', 1.0);
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
xlabel('Tan so f [Hz]'); ylabel('Pha [deg]');
ylim([-195 -80]); yticks([-180 -150 -120 -90]);

exportgraphics(fig5, fullfile(fig_dir, 'fig5_bode_vongdong_Type2.png'), 'Resolution', 300);
close(fig5);

% --- Hinh 6: Bode vong ap (G_vi vs G_ho_v) ---
f_v = logspace(-1, 3, 1000);
[mag_v0, ph_v0] = bode(G_vi,   2*pi*f_v);
[mag_v1, ph_v1] = bode(G_ho_v, 2*pi*f_v);
mag_v0_dB = 20*log10(squeeze(mag_v0)); ph_v0_deg = squeeze(ph_v0);
mag_v1_dB = 20*log10(squeeze(mag_v1)); ph_v1_deg = squeeze(ph_v1);

fig6 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 840 580]);

subplot(2, 1, 1);
semilogx(f_v, mag_v0_dB, '--b', 'LineWidth', 1.5); hold on; grid on; box on;
semilogx(f_v, mag_v1_dB, '-r',  'LineWidth', 1.9);
yline(0, ':k', 'LineWidth', 1.1);
plot(Wcp_vi0/(2*pi), 0, 'bo', 'MarkerSize', 6, 'MarkerFaceColor', 'b');
plot(Wcp_v/(2*pi),   0, 'ro', 'MarkerSize', 7, 'MarkerFaceColor', 'r');
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
ylabel('Bien do [dB]'); ylim([-60 80]);
title('Bode vong ap: Khong bu G_{vi}(s) vs. Co bu loai 2 G_{cv}(s)G_{vi}(s)');
legend({'Khong bu G_{vi}(s)', 'Co bu loai 2 G_{cv}(s)G_{vi}(s)'}, ...
    'Location', 'northeast', 'FontSize', 9.5);

info_v = {sprintf('Truoc bu: f_c = %.1f Hz | PM = %.1f deg | GM = %s', ...
                  Wcp_vi0/(2*pi), Pm_vi0, format_gm(Gm_vi0, Wcg_vi0)), ...
          sprintf('Sau bu  : f_{cv} = %.1f Hz | PM = %.1f deg | GM = %s', ...
                  Wcp_v/(2*pi), Pm_v, format_gm(Gm_v, Wcg_v)), ...
          sprintf('f_z = %.2f Hz, f_p = %.2f Hz, K_{cv} = %.2f', ...
                  cv.fz, cv.fp, cv.Kc)};
text(0.14, -36, info_v, 'FontSize', 9, 'BackgroundColor', 'w', ...
    'EdgeColor', [0.4 0.4 0.4], 'Margin', 4);

subplot(2, 1, 2);
semilogx(f_v, ph_v0_deg, '--b', 'LineWidth', 1.5); hold on; grid on; box on;
semilogx(f_v, ph_v1_deg, '-r',  'LineWidth', 1.9);
yline(-180, ':k', 'LineWidth', 1.1);
plot(Wcp_vi0/(2*pi), -180 + Pm_vi0, 'bo', 'MarkerSize', 6, 'MarkerFaceColor', 'b');
plot(Wcp_v/(2*pi),   -180 + Pm_v,   'ro', 'MarkerSize', 7, 'MarkerFaceColor', 'r');
xline(Wcp_v/(2*pi), '--r', 'LineWidth', 1.0);
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
xlabel('Tan so f [Hz]'); ylabel('Pha [deg]');
ylim([-195 10]); yticks([-180 -135 -90 -45 0]);

exportgraphics(fig6, fullfile(fig_dir, 'fig6_bode_vongap_Type2.png'), 'Resolution', 300);
close(fig6);

fprintf('\nDa xuat 2 do thi Bode tai: %s\n', fig_dir);

%% ========================================================================
%  HAM CUC BO: TONG HOP BO BU LOAI 2 THEO SLIDE CONTROL_PFC.PDF
%  ========================================================================
function res = design_type2(G, fc_Hz, PM_deg)
    wc = 2 * pi * fc_Hz;
    [mag_p, ph_p] = bode(G, wc);
    mag_p = squeeze(mag_p);
    ph_p  = squeeze(ph_p);

    % Thanh phan tich phan (1/s) dong gop -90 deg -> tinh pha can bu (theta_PD)
    theta_PD = -90 + PM_deg - ph_p;
    k  = sqrt((1 + sind(theta_PD)) / (1 - sind(theta_PD)));
    fz = fc_Hz / k;
    fp = fc_Hz * k;

    s   = tf('s');
    Gc1 = (1 / s) * (1 + s / (2 * pi * fz)) / (1 + s / (2 * pi * fp));
    [mag_c1, ~] = bode(Gc1, wc);
    mag_c1 = squeeze(mag_c1);

    Kc = 1 / (mag_c1 * mag_p);
    Gc = Kc * Gc1;

    res.Gc       = Gc;
    res.Gc1      = Gc1;
    res.Kc       = Kc;
    res.theta_PD = theta_PD;
    res.k        = k;
    res.fz       = fz;
    res.fp       = fp;
    res.mag_p    = mag_p;
    res.ph_p     = ph_p;
    res.mag_c1   = mag_c1;
end

function str = format_gm(Gm, Wcg)
    if isinf(Gm)
        str = 'Inf';
    elseif Gm == 0 && Wcg == 0
        % Khau tich phan kep 1/s^2 cham -180 deg tai f = 0; khong cat -180 deg voi f > 0
        str = 'Inf (f > 0)';
    else
        str = sprintf('%.2f dB', 20*log10(Gm));
    end
end
