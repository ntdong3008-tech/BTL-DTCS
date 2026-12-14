%% ========================================================================
%  BTL EE4331 - DE 35: BOOST PFC DUNG BO BU LOAI 2 (NHOM 7)
%  Buoc 4 - Chang 4.2: Kiem chung dinh luong kich ban nen (220 Vrms / 50 Hz, 1 kW)
%  ========================================================================
clear; clc; close all;

proj_dir = fileparts(mfilename('fullpath'));
cd(proj_dir);
run(fullfile(proj_dir, 'ThamSo_PFC_BU2.m'));

%% 1. CHAY MO PHONG SIMULINK
mdl = 'PFC_BU2';
if ~bdIsLoaded(mdl)
    load_system(fullfile(proj_dir, [mdl '.slx']));
end

fprintf('Dang chay mo phong %s (StopTime = %s s)...\n', mdl, get_param(mdl, 'StopTime'));
tic;
simOut = sim(mdl, 'ReturnWorkspaceOutputs', 'on');
t_sim = toc;
fprintf('Hoan thanh mo phong trong %.2f s.\n\n', t_sim);

ts_uo = simOut.get('sim_uo');
ts_iL = simOut.get('sim_iL');
ts_is = simOut.get('sim_is');
ts_us = simOut.get('sim_us');
ts_d  = simOut.get('sim_d');

%% 2. PHAN TICH XAC LAP TREN 5 CHU KY LUOI CUOI (0.25s - 0.35s)
t_start = 0.25;
t_end   = 0.35;                         % 5 chu ky 50 Hz = 0.1 s
dt      = 1e-6;                         % Luoi lay mau deu 1 MHz
N       = round((t_end - t_start) / dt); % 100,000 mau (dung boi nguyen cua T_grid)
t_u     = t_start + (0:N-1)' * dt;

% Loai bo diem trung thoi gian neu solver variable-step sinh ra
uo_u = local_interp_ts(ts_uo, t_u);
is_u = local_interp_ts(ts_is, t_u);
us_u = local_interp_ts(ts_us, t_u);

% Chi tieu dien ap ra DC
Vo_avg = mean(uo_u);
dVo_pp = max(uo_u) - min(uo_u);

% Chi tieu nguon luoi (PF, cong suat)
Us_rms_meas = sqrt(mean(us_u.^2));
Is_rms_meas = sqrt(mean(is_u.^2));
P_in        = mean(us_u .* is_u);
S_in        = Us_rms_meas * Is_rms_meas;
PF          = P_in / S_in;

% Phan tich FFT (10 Hz/bin -> song co ban 50 Hz nam dung tai bin 1 + 5 = 6)
Y_is = fft(is_u) / (N / 2);
Y_us = fft(us_u) / (N / 2);

k_fund  = 5;                            % 5 chu ky trong cua so 0.1 s
bin1    = 1 + k_fund;
Is1_mag = abs(Y_is(bin1));
phi_u1  = angle(Y_us(bin1));
phi_i1  = angle(Y_is(bin1));
DPF     = cos(phi_u1 - phi_i1);

% THDi bac 2..40 (100 Hz .. 2000 Hz) theo IEC 61000-3-2
bins_40  = 1 + (2:40) * k_fund;
THDi_40  = 100 * sqrt(sum(abs(Y_is(bins_40)).^2)) / Is1_mag;

% THDi tong cac song hai bac 2..999 (duoi 50 kHz, tach nhieu dong cat 100 kHz)
bins_sub = 1 + (2:999) * k_fund;
THDi_sub = 100 * sqrt(sum(abs(Y_is(bins_sub)).^2)) / Is1_mag;

% Do dap mach dong cuon cam cuc dai quanh dinh luoi (dung du lieu tho khong lam tron)
t_raw = ts_iL.Time;
iL_raw = ts_iL.Data;
idx_pk = find(t_raw >= 0.3345 & t_raw <= 0.3355);
t_pk   = t_raw(idx_pk);
iL_pk  = iL_raw(idx_pk);
Ts_sw  = 1 / fs;
n_sw   = floor((t_pk(end) - t_pk(1)) / Ts_sw);
diL_sw = zeros(n_sw, 1);
for m = 1:n_sw
    ta = t_pk(1) + (m-1)*Ts_sw;
    tb = ta + Ts_sw;
    seg = iL_pk(t_pk >= ta & t_pk <= tb);
    if numel(seg) >= 2
        diL_sw(m) = max(seg) - min(seg);
    end
end
diL_pp_max = max(diL_sw);
IL_pk_max  = max(iL_pk);

%% 3. KIEM CHUNG DINH LUONG & IN BANG KET QUA
fprintf('=== KET QUA MO PHONG NEN PFC_BU2 (220 Vrms / 50 Hz / 1 kW) ===\n');
fprintf('Dien ap ra trung binh Vo_avg : %.2f V    (Ly thuyet: 400.00 V)\n', Vo_avg);
fprintf('Dap mach dien ap dVo_pp      : %.2f V    (Ly thuyet Buoc 1: 9.70 V <= 10 V)\n', dVo_pp);
fprintf('Dap mach dong dinh diL_pp_max: %.2f A    (Ly thuyet Buoc 1: 1.00 A | %.1f%% cua %.2f A)\n', ...
    diL_pp_max, 100*diL_pp_max/IL_pk_max, IL_pk_max);
fprintf('Dien ap / Dong luoi RMS      : %.2f Vrms / %.3f Arms\n', Us_rms_meas, Is_rms_meas);
fprintf('Cong suat vao P_in / S_in    : %.1f W / %.1f VA\n', P_in, S_in);
fprintf('He so cong suat PF (DPF)     : %.5f (DPF = %.5f)  [Yeu cau >= 0.99]\n', PF, DPF);
fprintf('THDi (bac 2..40, IEC)        : %.2f %%   [Yeu cau < 5%%]\n', THDi_40);
fprintf('THDi (duoi 50 kHz)           : %.2f %%\n', THDi_sub);

assert(Vo_avg > 397 && Vo_avg < 403, 'Vo_avg lech qua +-3 V so voi 400 V!');
assert(PF >= 0.99,                   'PF khong dat >= 0.99!');
assert(THDi_40 < 5.0,                'THDi (bac 2..40) vuot qua 5%%!');

%% 4. VE VA XUAT HINH TONG HOP (300 DPI)
fig_dir = fullfile(proj_dir, 'figures');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

fig7 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 80 880 720]);

% Subplot 1: Dien ap ra u_o(t) toan qua trinh
subplot(3, 1, 1);
plot(ts_uo.Time, ts_uo.Data, 'b-', 'LineWidth', 1.3); hold on; grid on; box on;
yline(Vo_ref, '--r', 'LineWidth', 1.1);
xline(t_pwm_on, ':k', 'LineWidth', 1.0);
set(gca, 'FontName', 'Arial', 'FontSize', 10);
ylabel('u_o [V]'); ylim([220 430]); xlim([0 0.35]);
title(sprintf('Dien ap dau ra u_o(t)  |  Xac lap: V_{o,avg} = %.2f V, \\DeltaV_{o,pp} = %.2f V', Vo_avg, dVo_pp));
text(t_pwm_on + 0.005, 250, 'Mo xung PWM (0.05 s)', 'FontSize', 9);

% Subplot 2: Dong & ap luoi dong pha o xac lap
subplot(3, 1, 2);
idx_g = find(t_u >= 0.29 & t_u <= 0.35);
yyaxis left;
plot(t_u(idx_g), us_u(idx_g), 'b-', 'LineWidth', 1.4);
ylabel('u_s [V]'); ylim([-360 360]);
yyaxis right;
plot(t_u(idx_g), is_u(idx_g), 'r-', 'LineWidth', 1.4);
ylabel('i_s [A]'); ylim([-8 8]);
grid on; box on;
set(gca, 'FontName', 'Arial', 'FontSize', 10);
xlim([0.29 0.35]);
title(sprintf('Dong dien va dien ap luoi xac lap  |  PF = %.4f, THD_i (h=2..40) = %.2f%%', PF, THDi_40));
legend({'u_s(t)', 'i_s(t)'}, 'Location', 'northeast', 'FontSize', 9);

% Subplot 3: Zoom dap mach dong cuon cam i_L quanh dinh luoi
subplot(3, 1, 3);
idx_z = find(t_raw >= 0.3349 & t_raw <= 0.3351);
plot(t_raw(idx_z)*1e3, iL_raw(idx_z), 'Color', [0.05 0.5 0.2], 'LineWidth', 1.2);
grid on; box on;
set(gca, 'FontName', 'Arial', 'FontSize', 10);
xlabel('Thoi gian t [ms]'); ylabel('i_L [A]');
xlim([334.9 335.1]);
title(sprintf('Zoom dong cuon cam i_L(t) quanh dinh luoi (100 kHz)  |  \\Deltai_{L,pp,max} = %.2f A', diL_pp_max));

out_png = fullfile(fig_dir, 'fig7_mophong_nen_BU2.png');
exportgraphics(fig7, out_png, 'Resolution', 300);
close(fig7);
fprintf('\nDa xuat hinh tai: %s\n', out_png);

%% ========================================================================
function y_u = local_interp_ts(ts_obj, t_u)
    [t_uniq, ia] = unique(ts_obj.Time, 'stable');
    d_uniq = ts_obj.Data(ia);
    y_u = interp1(t_uniq, d_uniq, t_u, 'linear');
end
