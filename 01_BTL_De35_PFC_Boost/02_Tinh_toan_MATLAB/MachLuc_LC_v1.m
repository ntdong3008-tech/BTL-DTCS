%% ========================================================================
%  BTL EE4331 - DE 35: BOOST PFC DUNG BO BU LOAI 2 (NHOM 7)
%  Buoc 1: Kiem chung thong so & ve dac tinh chon phan tu thu dong L, C
%  ========================================================================
clear; clc; close all;

%% 1. THONG SO DAU VAO DE 35 & CHI TIEU THIET KE
Us_rms_nom   = 220;                 % Dien ap luoi danh dinh (Vrms)
Us_rms_list  = [198, 220, 242];     % Dai dien ap luoi +-10% (Vrms)
f_grid_nom   = 50;                  % Tan so luoi danh dinh (Hz)
f_grid_min   = 49.5;                % Tan so luoi min -1% (Hz)
f_grid_max   = 50.5;                % Tan so luoi max +1% (Hz)

Vo           = 400;                 % Dien ap dau ra DC (V)
Po           = 1000;                % Cong suat dinh muc (W)
fs           = 100e3;               % Tan so dong cat da chot (Hz)

% Chi tieu thiet ke da chot
ripple_i_pct_limit = 0.20;          % Gioi han dap mach dong dinh-dinh (20% IL_pk)
dVo_pp_limit       = 10;            % Gioi han dap mach ap dinh-dinh (10 Vpp <=> +-5 V)
t_hold             = 20e-3;         % Thoi gian duy tri 1 chu ky luoi (s)
Vo_min_hold        = 300;           % Dien ap toi thieu khi hold-up (V)

% Gia tri L, C da chot
L = 1.0e-3;                         % Cuon cam da chot (H)
C = 820e-6;                         % Tu dau ra da chot (F)

%% 2. KIEM CHUNG CHON CUON CAM L
Us_pk_max = sqrt(2) * max(Us_rms_list);
assert(Us_pk_max < Vo, 'Vi pham dieu kien Boost: Us_pk_max >= Vo!');

fprintf('=== KIEM CHUNG MACH LUC BOOST PFC (Po = %d W, Vo = %d V, fs = %.0f kHz) ===\n', ...
    Po, Vo, fs/1e3);
fprintf('Kiem tra dieu kien Boost: Us_pk_max = %.2f V < Vo = %.0f V (DAT)\n\n', ...
    Us_pk_max, Vo);

dI_pp_max = Vo / (4 * L * fs);      % Dap mach cuc dai tai u_in = Vo/2 (d = 0.5)

fprintf('--- Bang kiem chung cuon cam L = %.2f mH ---\n', L*1e3);
fprintf('%-10s %-10s %-10s %-12s %-12s %-12s\n', ...
    'Us_rms(V)', 'Is_rms(A)', 'IL_pk(A)', 'dI_pp_max(A)', 'Ripple(%)', 'L_min_20%(mH)');

for k = 1:numel(Us_rms_list)
    Us_rms = Us_rms_list(k);
    Is_rms = Po / Us_rms;
    IL_pk  = sqrt(2) * Is_rms;
    ripple_pct = 100 * dI_pp_max / IL_pk;
    L_min_20   = Vo / (4 * fs * ripple_i_pct_limit * IL_pk);

    assert(ripple_pct < ripple_i_pct_limit * 100, ...
        'Dap mach dong vuot qua gioi han 20%% tai Us_rms = %.0f V!', Us_rms);

    fprintf('%-10.0f %-10.2f %-10.2f %-12.3f %-12.2f %-12.3f\n', ...
        Us_rms, Is_rms, IL_pk, dI_pp_max, ripple_pct, L_min_20*1e3);
end

%% 3. KIEM CHUNG CHON TU DAU RA C
Io     = Po / Vo;
R_load = Vo^2 / Po;

C_min_50Hz   = Po / (2 * pi * f_grid_nom * Vo * dVo_pp_limit);
C_min_49p5Hz = Po / (2 * pi * f_grid_min * Vo * dVo_pp_limit);
C_min_hold   = 2 * Po * t_hold / (Vo^2 - Vo_min_hold^2);

Vd2_50     = Po / (4 * pi * f_grid_nom * C * Vo);
dVo_pp_50  = 2 * Vd2_50;
Vd2_49p5   = Po / (4 * pi * f_grid_min * C * Vo);
dVo_pp_49p5 = 2 * Vd2_49p5;

assert(dVo_pp_49p5 <= dVo_pp_limit, 'Dap mach ap vuot gioi han 10 Vpp o 49.5 Hz!');
assert(C >= C_min_hold, 'Tu C khong dat yeu cau hold-up time!');

fprintf('\n--- Bang kiem chung tu dau ra C = %.0f uF (Io = %.2f A, R = %.0f Ohm) ---\n', ...
    C*1e6, Io, R_load);
fprintf('C_min (50.0 Hz, dVo_pp <= 10 V) : %.2f uF\n', C_min_50Hz*1e6);
fprintf('C_min (49.5 Hz, worst-case)     : %.2f uF\n', C_min_49p5Hz*1e6);
fprintf('C_min_hold (20 ms, >= 300 V)    : %.2f uF\n', C_min_hold*1e6);
fprintf('Tai C = %.0f uF -> 50.0 Hz: Vd2 = %.2f V (dVo_pp = %.2f V)\n', ...
    C*1e6, Vd2_50, dVo_pp_50);
fprintf('Tai C = %.0f uF -> 49.5 Hz: Vd2 = %.2f V (dVo_pp = %.2f V)\n', ...
    C*1e6, Vd2_49p5, dVo_pp_49p5);

%% 4. VE & LUU 2 DO THI DAC TINH MINH HOA (300 DPI)
fig_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(fig_dir, 'dir')
    mkdir(fig_dir);
end

% --- Hinh 1: Dac tinh dien ap sau chinh luu va dap mach dong L ---
t = linspace(0, 10e-3, 2000);       % Nua chu ky luoi 50 Hz (0 -> 10 ms)
w_nom = 2 * pi * f_grid_nom;
colors = {[0.85 0.33 0.10], [0.00 0.45 0.74], [0.47 0.67 0.19]};
labels = {'U_s = 198 V (-10%)', 'U_s = 220 V (Danh dinh)', 'U_s = 242 V (+10%)'};

fig1 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 840 620]);

subplot(2, 1, 1); hold on; grid on; box on;
for k = 1:numel(Us_rms_list)
    u_in = sqrt(2) * Us_rms_list(k) * abs(sin(w_nom * t));
    plot(t*1e3, u_in, 'LineWidth', 1.6, 'Color', colors{k}, 'DisplayName', labels{k});
end
yline(Vo/2, '--k', 'LineWidth', 1.2, 'DisplayName', 'V_o/2 = 200 V (d = 0.5)');
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
ylabel('u_{in}(t) [V]');
title('Dien ap sau cau chinh luu |u_s(t)| trong nua chu ky luoi (50 Hz)');
legend('Location', 'south', 'NumColumns', 2);
xlim([0 10]); ylim([0 380]);

subplot(2, 1, 2); hold on; grid on; box on;
for k = 1:numel(Us_rms_list)
    u_in = sqrt(2) * Us_rms_list(k) * abs(sin(w_nom * t));
    d_t  = 1 - u_in / Vo;
    dI_t = Vo * d_t .* (1 - d_t) / (L * fs);
    plot(t*1e3, dI_t, 'LineWidth', 1.6, 'Color', colors{k}, 'DisplayName', labels{k});
end
yline(dI_pp_max, '--r', 'LineWidth', 1.2, 'DisplayName', ...
    sprintf('\\Delta I_{L,pp,max} = %.2f A (d = 0.5)', dI_pp_max));
set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
xlabel('Thoi gian t [ms]');
ylabel('\Delta i_{L,pp}(t) [A]');
title(sprintf('Do dap mach dong cuon cam L = %.1f mH, f_s = %.0f kHz', L*1e3, fs/1e3));
legend('Location', 'south', 'NumColumns', 2);
xlim([0 10]); ylim([0 1.25]);

exportgraphics(fig1, fullfile(fig_dir, 'fig1_inductor_ripple.png'), 'Resolution', 300);
close(fig1);

% --- Hinh 2: Dac tinh chon tu dau ra C ---
C_vec = linspace(400e-6, 1500e-6, 500);
dVo_50   = Po ./ (2 * pi * f_grid_nom * C_vec * Vo);
dVo_49p5 = Po ./ (2 * pi * f_grid_min * C_vec * Vo);

fig2 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 840 500]);
hold on; grid on; box on;

plot(C_vec*1e6, dVo_50, 'b-', 'LineWidth', 1.7, 'DisplayName', 'f_{luoi} = 50.0 Hz');
plot(C_vec*1e6, dVo_49p5, 'r--', 'LineWidth', 1.7, 'DisplayName', 'f_{luoi} = 49.5 Hz (-1% worst-case)');

yline(dVo_pp_limit, ':k', 'LineWidth', 1.4, 'DisplayName', 'Gioi han thiet ke 10 V_{pp} (\pm5 V)');
yline(0.05 * Vo, '-.m', 'LineWidth', 1.3, 'DisplayName', 'Nguong TI 5% V_o = 20 V_{pp}');
xline(C_min_hold*1e6, '--', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.3, ...
    'DisplayName', sprintf('C_{min,hold} = %.1f \\muF (20 ms)', C_min_hold*1e6));

plot(C*1e6, dVo_pp_50, 'bo', 'MarkerSize', 8, 'MarkerFaceColor', 'b', 'HandleVisibility', 'off');
plot(C*1e6, dVo_pp_49p5, 'rs', 'MarkerSize', 8, 'MarkerFaceColor', 'r', ...
    'DisplayName', sprintf('Chon C = %.0f \\muF (9.70 V_{pp} @50Hz; 9.80 V_{pp} @49.5Hz)', C*1e6));

text(C*1e6 + 25, dVo_pp_49p5 + 1.2, ...
    sprintf('C = %.0f \\muF\n\\Delta V_{o,pp} = %.2f V (49.5 Hz)', C*1e6, dVo_pp_49p5), ...
    'FontName', 'Arial', 'FontSize', 10, 'FontWeight', 'bold', 'Color', [0.6 0 0]);

set(gca, 'FontName', 'Arial', 'FontSize', 10.5);
xlabel('Dien dung tu dau ra C [\muF]');
ylabel('Do dap mach dien ap dinh-dinh \Delta V_{o,pp} [V]');
title('Dac tinh dap mach dien ap 100 Hz theo dien dung tu C (P_o = 1 kW, V_o = 400 V)');
legend('Location', 'northeast');
xlim([400 1500]); ylim([4 24]);

exportgraphics(fig2, fullfile(fig_dir, 'fig2_capacitor_ripple.png'), 'Resolution', 300);
close(fig2);

fprintf('\nDa xuat 2 do thi tai: %s\n', fig_dir);
