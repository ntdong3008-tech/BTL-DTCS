%% ========================================================================
%  BTL EE4331 - DE 35: BOOST PFC DUNG BO BU LOAI 2 (NHOM 7)
%  Buoc 2: Mo hinh hoa & kiem chung Bode ham truyen ha bac G_id(s), G_vi(s)
%  ========================================================================
clear; clc; close all;

%% 1. THONG SO DA CHOT TU BUOC 1
Us_rms = 220;                       % Dien ap luoi danh dinh (Vrms)
Vo     = 400;                       % Dien ap dau ra DC (V)
Po     = 1000;                      % Cong suat dinh muc (W)
L      = 1.0e-3;                    % Cuon cam (H)
C      = 820e-6;                    % Tu dau ra (F)
R      = Vo^2 / Po;                 % Tai tuong duong (160 Ohm)

%% 2. HAM TRUYEN HA BAC VONG DONG G_id(s) VA VONG AP G_vi(s)
s  = tf('s');
wp = 2 / (R * C);                   % Tan so goc cuc cua G_vi (rad/s)

G_id = Vo / (s * L);                % Vong dong: i_L(s) / d(s)  [A]
G_vi = (Us_rms / Vo) * (R / 2) / (1 + s / wp);  % Vong ap: u_o(s) / i_L(s) [V/A]

% Thong so dac trung & kiem chung so hoc
f_0dB_id = Vo / (2 * pi * L);
fp_vi    = wp / (2 * pi);
Gvi_DC   = (Us_rms / Vo) * (R / 2);

[m_id15, p_id15] = bode(G_id, 2*pi*15e3);
[m_vi15, p_vi15] = bode(G_vi, 2*pi*15);

assert(abs(f_0dB_id - 63662) < 10, 'Sai tan so cat 0 dB cua G_id!');
assert(abs(Gvi_DC - 44) < 1e-6, 'Sai do loi DC cua G_vi!');
assert(abs(fp_vi - 2.426) < 0.01, 'Sai tan so cuc f_p cua G_vi!');

fprintf('=== KIEM CHUNG MO HINH HA BAC BOOST PFC ===\n');
fprintf('G_id(s) = %.0f / (%.1e*s)  |  f_0dB = %.2f kHz\n', Vo, L, f_0dB_id/1e3);
fprintf('  Tai f = 15 kHz: |G_id| = %.2f dB (%.2f A), Pha = %.1f deg\n', ...
    20*log10(m_id15), m_id15, p_id15);
fprintf('G_vi(s) = %.1f / (1 + s/%.2f) |  f_p = %.2f Hz, Gvi(0) = %.1f V/A (%.2f dB)\n', ...
    Gvi_DC, wp, fp_vi, Gvi_DC, 20*log10(Gvi_DC));
fprintf('  Tai f = 15 Hz : |G_vi| = %.2f dB (%.2f V/A), Pha = %.1f deg\n', ...
    20*log10(m_vi15), m_vi15, p_vi15);

%% 3. VE VA XUAT 2 DO THI BODE HA BAC (TRUC TAN SO Hz, 300 DPI)
fig_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

% --- Hinh 3: Bode vong dong G_id(s) ---
f_id = logspace(2, 6, 800);
[mag_id, ph_id] = bode(G_id, 2*pi*f_id);
mag_id_dB = 20*log10(squeeze(mag_id));
ph_id_deg = squeeze(ph_id);

fig3 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 800 560]);

subplot(2, 1, 1);
semilogx(f_id, mag_id_dB, 'b-', 'LineWidth', 1.8); hold on; grid on; box on;
yline(0, '--k', 'LineWidth', 1.1);
xregion(10e3, 20e3, 'FaceColor', [0.1 0.65 0.3], 'FaceAlpha', 0.14);
plot(f_0dB_id, 0, 'ro', 'MarkerSize', 7, 'MarkerFaceColor', 'r');
text(f_0dB_id * 1.15, 7, sprintf('f_{0dB} = %.1f kHz', f_0dB_id/1e3), ...
    'FontSize', 10, 'FontWeight', 'bold', 'Color', [0.75 0 0]);
text(14e3, 35, 'Vung chon f_{ci}: 10-20 kHz', 'HorizontalAlignment', 'center', ...
    'FontSize', 9.5, 'FontWeight', 'bold', 'Color', [0.05 0.45 0.2], 'BackgroundColor', 'w');
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
ylabel('Bien do [dB]'); ylim([-30 60]);
title('Bode ha bac vong dong G_{id}(s) = U_o / (sL)');

subplot(2, 1, 2);
semilogx(f_id, ph_id_deg, 'b-', 'LineWidth', 1.8); hold on; grid on; box on;
xregion(10e3, 20e3, 'FaceColor', [0.1 0.65 0.3], 'FaceAlpha', 0.14);
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
xlabel('Tan so f [Hz]'); ylabel('Pha [deg]');
ylim([-120 -60]); yticks([-120 -90 -60]);

exportgraphics(fig3, fullfile(fig_dir, 'fig3_bode_Gid.png'), 'Resolution', 300);
close(fig3);

% --- Hinh 4: Bode vong ap G_vi(s) ---
f_vi = logspace(-1, 3, 800);
[mag_vi, ph_vi] = bode(G_vi, 2*pi*f_vi);
mag_vi_dB = 20*log10(squeeze(mag_vi));
ph_vi_deg = squeeze(ph_vi);

fig4 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 800 560]);

subplot(2, 1, 1);
semilogx(f_vi, mag_vi_dB, 'b-', 'LineWidth', 1.8); hold on; grid on; box on;
yline(0, '--k', 'LineWidth', 1.1);
xregion(10, 20, 'FaceColor', [0.1 0.65 0.3], 'FaceAlpha', 0.14);
plot(fp_vi, 20*log10(Gvi_DC) - 3.01, 'ro', 'MarkerSize', 7, 'MarkerFaceColor', 'r');
text(fp_vi * 0.85, 22, sprintf('f_p = %.2f Hz (-3 dB)', fp_vi), ...
    'HorizontalAlignment', 'right', 'FontSize', 9.5, 'FontWeight', 'bold', 'Color', [0.75 0 0]);
text(28, 28, 'Vung chon f_{cv}: 10-20 Hz', 'HorizontalAlignment', 'left', ...
    'FontSize', 9.5, 'FontWeight', 'bold', 'Color', [0.05 0.45 0.2], 'BackgroundColor', 'w');
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
ylabel('Bien do [dB]'); ylim([-20 40]);
title('Bode ha bac vong ap G_{vi}(s) = (U_s/U_o)(R/2) / (1 + s/\omega_p)');

subplot(2, 1, 2);
semilogx(f_vi, ph_vi_deg, 'b-', 'LineWidth', 1.8); hold on; grid on; box on;
xregion(10, 20, 'FaceColor', [0.1 0.65 0.3], 'FaceAlpha', 0.14);
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
xlabel('Tan so f [Hz]'); ylabel('Pha [deg]');
ylim([-100 10]); yticks([-90 -45 0]);

exportgraphics(fig4, fullfile(fig_dir, 'fig4_bode_Gvi.png'), 'Resolution', 300);
close(fig4);

fprintf('\nDa xuat 2 do thi Bode tai: %s\n', fig_dir);
