%% ========================================================================
%  BTL EE4331 - DE 35: BOOST PFC DUNG BO BU LOAI 2 (NHOM 7)
%  SCRIPT THAM SO & KIEM CHUNG CHUAN MATLAB R2025b (KHONG DUNG powerlib)
%  MCU chot cho toan bo bao cao: STMicroelectronics STM32F103C8T6
%    - ARM Cortex-M3 72 MHz (khong FPU -> dung so cham co dinh Q15/int32)
%    - ADC 12-bit (0..3.3 V -> 0..4095), TIM1 Center-aligned 100 kHz (ARR=360)
%
%  Huong dan su dung:
%    1) Chay file nay truoc khi bam Run tren MP_PFC_BOOST.slx hoac
%       MP_PFC_BOOST_DIGITAL.slx (MATLAB R2025b).
%    2) Sau khi mo phong xong, goi ham phan_tich_pfc(...) o cuoi file de
%       tinh ngay Vo_avg, dVo_pp, diL_pp_max, PF, DPF, THDi (bac 2..40).
%  ========================================================================
clear; clc;

%% 1. THONG SO NGUON LUOI, TAI & MACH LUC (BUOC 1 - KHOP MP_PFC_BOOST)
Us_rms   = 220;                    % Dien ap luoi hieu dung danh dinh [Vrms]
Us_pk    = Us_rms * sqrt(2);       % Bien do dinh danh dinh = 311.127 [V]
f_grid   = 50;                     % Tan so luoi danh dinh [Hz]
Vo_ref   = 400;                    % Dien ap dau ra DC dat [V]
Po       = 1000;                   % Cong suat dinh muc [W]
R_load   = Vo_ref^2 / Po;          % Dien tro tai 100% = 160 [Ohm]
R_50     = Vo_ref^2 / (0.5 * Po);  % Tai 50%  = 320 [Ohm]
R_200    = Vo_ref^2 / (2.0 * Po);  % Tai 200% = 80  [Ohm]

fs       = 100e3;                  % Tan so dong cat [Hz]
L_val    = 1.0e-3;                 % Cuon cam Boost [H]
r_L      = 0.05;                   % Noi tro cuon cam [Ohm]
C_val    = 820e-6;                 % Tu loc dau ra [F]
r_esr    = 0.03;                   % Noi tro tu (ESR) [Ohm]

% Gioi han & khoi dong mem
t_pwm_on = 0.05;                   % Thoi diem mo xung PWM [s]
Vc_pre   = 305;                    % Dien ap tu sau nap tien khoi dong [V]
t_ss     = 0.05;                   % Thoi gian doc mem 305V -> 400V [s]
Iv_peak_max = 16;                  % Gioi han dinh dong dat [A] (du cho qua tai 200% ~14A)
D_min    = 0.01;                   % Gioi han duoi he so dieu che
D_max    = 0.95;                   % Gioi han tren he so dieu che

%% 2. MO HINH HA BAC & BO BU LOAI 2 LIEN TUC (BUOC 2 & BUOC 3)
s  = tf('s');
wp = 2 / (R_load * C_val);         % Tan so goc cuc cua G_vi = 15.2439 [rad/s]

G_id = Vo_ref / (s * L_val);                             % Doi tuong vong dong [A]
G_vi = (Us_rms / Vo_ref) * (R_load / 2) / (1 + s / wp);  % Doi tuong vong ap [V/A]

% --- Vong dong dien: fci = 10 kHz, PMi = 60 deg (ECEN 5807 Design #2) ---
fci = 10e3;
PMi = 60;
ci  = local_design_type2(G_id, fci, PMi);
[num_ci_raw, den_ci_raw] = tfdata(ci.Gc, 'v');
num_ci = num_ci_raw(2:3) / den_ci_raw(1);   % [36833.865  6.201255e8]
den_ci = den_ci_raw / den_ci_raw(1);        % [1  234491.67  0]

% --- Vong dien ap: fcv = 15 Hz, PMv = 45 deg ---
fcv = 15;
PMv = 45;
cv  = local_design_type2(G_vi, fcv, PMv);
[num_cv_raw, den_cv_raw] = tfdata(cv.Gc, 'v');
num_cv = num_cv_raw(2:3) / den_cv_raw(1);   % [26.2228  1264.364]
den_cv = den_cv_raw / den_cv_raw(1);        % [1  184.2254  0]

%% 3. THONG SO PHAN CUNG & NGOAI VI STM32F103C8T6 (BUOC 5)
SYSCLK_Hz  = 72e6;                 % Xung nhip CPU & TIM1 [Hz]
Vref_adc   = 3.3;                  % Dien ap tham chieu ADC 12-bit [V]
ADC_max    = 4095;                 % 2^12 - 1

% Dai do cam bien & he so chuyen doi H [count / don vi vat ly]
Uo_max     = 500;                  % Dai do dien ap DC ra [V]
IL_max     = 20;                   % Dai do dong cuon cam [A]
Us_max_abs = 400;                  % Dai do dien ap luoi luong cuc +-400 V (tong 800 V)

Ksens_v    = Vref_adc / Uo_max;         % 6.6 mV/V
Ksens_i    = Vref_adc / IL_max;         % 0.165 V/A
Ksens_us   = Vref_adc / (2*Us_max_abs); % 4.125 mV/V (offset +1.65 V)

Hv         = ADC_max / Uo_max;          % 8.19 count/V
Hi         = ADC_max / IL_max;          % 204.75 count/A
Hus        = ADC_max / (2*Us_max_abs);  % 5.11875 count/V
Us_off_cnt = 2048;                      % Offset ADC luoi (tuong duong 1.65 V)
Vo_ref_cnt = round(Vo_ref * Hv);        % 3276 count

% DPWM TIM1 che do Center-aligned (dem len-xuong, fs = 100 kHz)
ARR        = SYSCLK_Hz / (2 * fs);      % 360
Kd         = 1 / ARR;                   % 1/360 = 0.00277778 count^-1
CCR_min    = ceil(D_min * ARR);         % 4   (duty min = 1.11%)
CCR_max    = floor(D_max * ARR);        % 342 (duty max = 95.00%)
Iv_cnt_max = round(Iv_peak_max * Hi);   % 3276 count (tuong duong 16 A dinh)

% 2 tan so trich mau & tre tinh toan (ECEN 5807 Design #2)
Tsi        = 10e-6;                % Chu ky vong dong = 10 us (100 kHz)
Tsv        = 200e-6;               % Chu ky vong ap   = 200 us (5 kHz = 20*Tsi)
td1        = 2.5e-6;               % Tre ADC (~1.17us) + CPU Q15/int32 (~1.3us)

%% 4. HIEU CHINH NGOAI VI, GIAN DOAN HOA TUSTIN & KIEM CHUNG MIEN Z
Gci_eff_s = ci.Gc / (Kd * Hi);     % Bo bu dong so truoc Tustin (scale = 360/204.75)
Gcv_eff_s = cv.Gc * (Hi / Hv);     % Bo bu ap so truoc Tustin   (scale = 25)

Gci_z = c2d(Gci_eff_s, Tsi, 'tustin');
Gcv_z = c2d(Gcv_eff_s, Tsv, 'tustin');

[bz_i, az_i] = tfdata(Gci_z, 'v');
[bz_v, az_v] = tfdata(Gcv_z, 'v');
bz_i = bz_i / az_i(1); az_i = az_i / az_i(1);
bz_v = bz_v / az_v(1); az_v = az_v / az_v(1);

% Kiem chung du tru pha & du tru bien mien z (xet ca tre td1 = 2.5 us)
Gid_zoh = c2d(G_id, Tsi, 'zoh');
Gvi_zoh = c2d(G_vi, Tsv, 'zoh');

L_i_0   = Gci_z * (Kd * Hi) * Gid_zoh;
[Gm_i0, Pm_i0, Wcg_i0, Wcp_i0] = margin(L_i_0);

L_i_td1 = L_i_0 * tf(1, 1, 'InputDelay', td1);
[Gm_itd, Pm_itd, Wcg_itd, Wcp_itd] = margin(L_i_td1);

L_v_0   = Gcv_z * (Hv / Hi) * Gvi_zoh;
[Gm_v0, Pm_v0, Wcg_v0, Wcp_v0] = margin(L_v_0);

%% 5. THAM SO KHOI SOGI-PLL 1 PHA CHUAN HOA (CHO KICH BAN LUOI MEO HAI)
k_sogi  = 1.0;                     % He so khuay dai SOGI (can bang toc do & loc hai)
w0_pll  = 2 * pi * f_grid;         % Tan so goc danh dinh = 314.159 rad/s
fn_pll  = 10;                      % Tan so tu nhien vong khoa pha = 10 Hz
zeta_pll = 0.707;                  % He so tat dan toi uu
wn_pll  = 2 * pi * fn_pll;
Kp_pll  = 2 * zeta_pll * wn_pll;   % 88.844
Ki_pll  = wn_pll^2;                % 3947.84

%% 6. KIEM CHUNG KHOP SO LIEU BAN GIAO (ASSERT)
assert(abs(ci.fz - 2679.49) < 0.5,      'Sai lech fzi!');
assert(abs(ci.fp - 37320.51) < 1.0,     'Sai lech fpi!');
assert(abs(ci.Kc - 2644.55) < 1.0,      'Sai lech Kci!');
assert(abs(cv.fz - 7.6738) < 0.01,      'Sai lech fzv!');
assert(abs(cv.fp - 29.3204) < 0.02,     'Sai lech fpv!');
assert(abs(cv.Kc - 6.8631) < 0.01,      'Sai lech Kcv!');

assert(abs(-az_i(2) - 0.920616) < 5e-5, 'Sai lech a1 vong dong STM32!');
assert(abs(-az_i(3) - 0.079384) < 5e-5, 'Sai lech a2 vong dong STM32!');
assert(abs(bz_i(1)  - 0.161601) < 5e-5, 'Sai lech b0 vong dong STM32!');
assert(abs(bz_i(2)  - 0.025094) < 5e-5, 'Sai lech b1 vong dong STM32!');
assert(abs(bz_i(3)  + 0.136507) < 5e-5, 'Sai lech b2 vong dong STM32!');

assert(abs(-az_v(2) - 1.963821) < 5e-5, 'Sai lech a1 vong ap STM32!');
assert(abs(-az_v(3) + 0.963821) < 5e-5, 'Sai lech a2 vong ap STM32!');
assert(abs(bz_v(1)  - 0.064682) < 5e-5, 'Sai lech b0 vong ap STM32!');

assert(Pm_itd > 30 && 20*log10(Gm_itd) > 6, 'Vong dong so khong du bien do on dinh!');

%% 7. IN TOM TAT THONG SO RA COMMAND WINDOW
fprintf('=========================================================================\n');
fprintf('  NHOM 7 (DE 35) - THONG SO CHUAN HOA CHO MATLAB R2025b (STM32F103C8T6)  \n');
fprintf('=========================================================================\n');
fprintf('[1] Mach luc: Us=%.0f Vrms/%.0f Hz | Vo=%.0f V | Po=%.0f W (R=%.0f Ohm)\n', ...
    Us_rms, f_grid, Vo_ref, Po, R_load);
fprintf('    L=%.1f mH (rL=%.2f Ohm) | C=%.0f uF (ESR=%.2f Ohm) | fs=%.0f kHz\n', ...
    L_val*1e3, r_L, C_val*1e6, r_esr, fs/1e3);
fprintf('[2] Bo bu lien tuc (Transfer Fcn):\n');
fprintf('    Vong dong (fci=10kHz, PM=60deg): num_ci = [%.4f, %.6e] | den_ci = [1, %.4f, 0]\n', ...
    num_ci(1), num_ci(2), den_ci(2));
fprintf('    Vong ap   (fcv=15Hz,  PM=45deg): num_cv = [%.4f, %.4f] | den_cv = [1, %.4f, 0]\n', ...
    num_cv(1), num_cv(2), den_cv(2));
fprintf('[3] STM32F103C8T6 (ADC 12-bit 0-3.3V, TIM1 Up-Down ARR=%d, Kd=1/%d):\n', ARR, ARR);
fprintf('    Hv=%.2f cnt/V (Vo_ref=%d) | Hi=%.2f cnt/A (Iv_max=%dA -> %d cnt) | Hus=%.5f cnt/V\n', ...
    Hv, Vo_ref_cnt, Hi, Iv_peak_max, Iv_cnt_max, Hus);
fprintf('    Tsi=%.0f us | Tsv=%.0f us | td1=%.1f us | CCR in [%d, %d]\n', ...
    Tsi*1e6, Tsv*1e6, td1*1e6, CCR_min, CCR_max);
fprintf('[4] Phuong trinh sai phan Tustin:\n');
fprintf('    I controller (Tsi=10us):\n');
fprintf('      y = %.6f*y1 + %.6f*y2 + %.6f*e + %.7f*e1 + (%.6f)*e2;\n', ...
    -az_i(2), -az_i(3), bz_i(1), bz_i(2), bz_i(3));
fprintf('    U controller (Tsv=200us):\n');
fprintf('      y = %.6f*y1 + (%.6f)*y2 + %.7f*e + %.9f*e1 + (%.7f)*e2;\n', ...
    -az_v(2), -az_v(3), bz_v(1), bz_v(2), bz_v(3));
fprintf('[5] Kiem chung on dinh mien Z:\n');
fprintf('    Vong dong (ZOH, td1=0 us)    : fc=%.0f Hz | PM=%.2f deg | GM=%.2f dB\n', ...
    Wcp_i0/(2*pi), Pm_i0, 20*log10(Gm_i0));
fprintf('    Vong dong (ZOH + td1=2.5 us) : fc=%.0f Hz | PM=%.2f deg | GM=%.2f dB\n', ...
    Wcp_itd/(2*pi), Pm_itd, 20*log10(Gm_itd));
fprintf('    Vong ap   (ZOH, Tsv=200 us)  : fc=%.2f Hz | PM=%.2f deg | GM=%.2f dB\n', ...
    Wcp_v0/(2*pi), Pm_v0, 20*log10(Gm_v0));
fprintf('[6] SOGI-PLL 1 pha: k_sogi=%.1f | w0=%.3f rad/s | Kp=%.3f | Ki=%.2f\n', ...
    k_sogi, w0_pll, Kp_pll, Ki_pll);
fprintf('=========================================================================\n\n');

%% ========================================================================
%  HAM HO TRO CUC BO & HAM PHAN TICH KICH BAN MO PHONG CHO MINH
%  ========================================================================
function res = local_design_type2(G, fc_Hz, PM_deg)
    wc = 2 * pi * fc_Hz;
    [mag_p, ph_p] = bode(G, wc);
    mag_p = squeeze(mag_p);
    ph_p  = squeeze(ph_p);

    theta_PD = -90 + PM_deg - ph_p;
    k  = sqrt((1 + sind(theta_PD)) / (1 - sind(theta_PD)));
    fz = fc_Hz / k;
    fp = fc_Hz * k;

    s   = tf('s');
    Gc1 = (1 / s) * (1 + s / (2 * pi * fz)) / (1 + s / (2 * pi * fp));
    [mag_c1, ~] = bode(Gc1, wc);
    mag_c1 = squeeze(mag_c1);

    Kc = 1 / (mag_c1 * mag_p);
    res.Gc = Kc * Gc1;
    res.Kc = Kc;
    res.fz = fz;
    res.fp = fp;
end

function metrics = phan_tich_pfc(t, uo, iL, is, us, f_grid, t_start, t_end)
% PHAN_TICH_PFC Tinh chi tieu chat luong dien nang PFC tren cua so [t_start, t_end]
% Cach dung (sau khi mo phong xuat Scope/To Workspace):
%   m = phan_tich_pfc(t, uo, iL, is, us, 50, 0.25, 0.35);
    if nargin < 6 || isempty(f_grid),  f_grid = 50;   end
    if nargin < 7 || isempty(t_start), t_start = 0.25; end
    if nargin < 8 || isempty(t_end),   t_end = 0.35;   end

    [t_u, ia] = unique(t(:), 'stable');
    uo = uo(ia); iL = iL(ia); is = is(ia); us = us(ia);

    dt = 1e-6;
    n_cyc = max(1, round((t_end - t_start) * f_grid));
    t_win = n_cyc / f_grid;
    t_grid = (t_start : dt : (t_start + t_win - dt))';
    N = numel(t_grid);

    uo_g = interp1(t_u, uo, t_grid, 'linear');
    is_g = interp1(t_u, is, t_grid, 'linear');
    us_g = interp1(t_u, us, t_grid, 'linear');

    metrics.Vo_avg  = mean(uo_g);
    metrics.dVo_pp  = max(uo_g) - min(uo_g);
    metrics.Vo_peak = max(uo);

    P_in = mean(us_g .* is_g);
    S_in = sqrt(mean(us_g.^2)) * sqrt(mean(is_g.^2));
    metrics.PF = P_in / S_in;

    Y_is = fft(is_g) / (N / 2);
    Y_us = fft(us_g) / (N / 2);
    bin1 = 1 + n_cyc;
    Is1  = abs(Y_is(bin1));
    metrics.DPF = cos(angle(Y_us(bin1)) - angle(Y_is(bin1)));

    bins_40 = 1 + (2:40) * n_cyc;
    metrics.THDi_40 = 100 * sqrt(sum(abs(Y_is(bins_40)).^2)) / Is1;

    % Do dap mach dong cuon cam quanh dinh nua chu ky cuoi
    idx_pk = find(t_u >= (t_end - 0.008) & t_u <= (t_end - 0.002));
    Ts_sw = 1 / 100e3;
    n_sw = floor((t_u(idx_pk(end)) - t_u(idx_pk(1))) / Ts_sw);
    diL_sw = zeros(max(n_sw, 1), 1);
    for k = 1:n_sw
        ta = t_u(idx_pk(1)) + (k-1)*Ts_sw;
        seg = iL(t_u >= ta & t_u <= ta + Ts_sw);
        if numel(seg) >= 2, diL_sw(k) = max(seg) - min(seg); end
    end
    metrics.diL_pp_max = max(diL_sw);

    fprintf('--- KET QUA PHAN TICH [%.3f -> %.3f s] (f_grid=%.2f Hz) ---\n', ...
        t_start, t_start + t_win, f_grid);
    fprintf('  Vo_avg = %.2f V | dVo_pp = %.2f V | Vo_peak = %.2f V\n', ...
        metrics.Vo_avg, metrics.dVo_pp, metrics.Vo_peak);
    fprintf('  diL_pp_max = %.2f A | PF = %.5f | DPF = %.5f | THDi(2..40) = %.2f %%\n', ...
        metrics.diL_pp_max, metrics.PF, metrics.DPF, metrics.THDi_40);
end
