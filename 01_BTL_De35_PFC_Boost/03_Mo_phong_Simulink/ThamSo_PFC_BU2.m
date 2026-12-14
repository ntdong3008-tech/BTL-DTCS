%% ========================================================================
%  BTL EE4331 - DE 35: BOOST PFC DUNG BO BU LOAI 2 (NHOM 7)
%  File thong so chuan cho mo hinh Simulink: PFC_BU2.slx
%  Tu dong nap qua InitFcn cua PFC_BU2.slx khi bam Run.
%  ========================================================================

%% 1. THONG SO NGUON LUOI & TAI (BUOC 1)
Us_rms = 220;                       % Dien ap luoi hieu dung danh dinh [Vrms]
f_grid = 50;                        % Tan so luoi danh dinh [Hz]
Vo_ref = 400;                       % Dien ap dau ra DC dat [V]
Po     = 1000;                      % Cong suat dinh muc [W]
R_load = Vo_ref^2 / Po;             % Dien tro tai tuong duong = 160 [Ohm]

%% 2. THONG SO MACH LUC & KHOI DONG MEM
fs       = 100e3;                   % Tan so dong cat [Hz]
L_val    = 1.0e-3;                  % Cuon cam Boost [H]
C_val    = 820e-6;                  % Tu loc dau ra [F]

% Tham so ky sinh sat thuc te (dong nhat voi ban MP_PFC_BOOST;
% co the doi ve 1e-4 khi can doi chieu truong hop ly tuong)
r_L      = 0.05;                    % Noi tro cuon cam [Ohm]
r_esr    = 0.03;                    % Noi tro tu (ESR) [Ohm]

Vc0      = 250;                     % Dien ap ban dau tren tu C [V]
t_pwm_on = 0.05;                    % Thoi diem mo xung PWM (khoi dong mem) [s]
Vc_pre   = 305;                     % Dien ap tu sau nap tien khoi dong [V]
t_ss     = 0.05;                    % Thoi gian doc mem tang ap dat -> Vo_ref [s]
Iv_max   = 12;                      % Gioi han dong dat hieu dung toi da [A]

%% 3. MO HINH HA BAC & TONG HOP BO BU LOAI 2 (BUOC 2 & BUOC 3)
s  = tf('s');
wp = 2 / (R_load * C_val);          % Tan so goc cuc cua G_vi [rad/s]

G_id = Vo_ref / (s * L_val);                            % Doi tuong vong dong [A]
G_vi = (Us_rms / Vo_ref) * (R_load / 2) / (1 + s / wp); % Doi tuong vong ap [V/A]

% --- Vong dong dien: fci = 10 kHz, PMi = 60 deg (ECEN 5807 Design #2) ---
fci = 10e3;
PMi = 60;
ci  = local_design_type2(G_id, fci, PMi);
[num_ci_raw, den_ci_raw] = tfdata(ci.Gc, 'v');
num_ci = num_ci_raw(2:3) / den_ci_raw(1);
den_ci = den_ci_raw / den_ci_raw(1);

% --- Vong dien ap: fcv = 15 Hz, PMv = 45 deg ---
fcv = 15;
PMv = 45;
cv  = local_design_type2(G_vi, fcv, PMv);
[num_cv_raw, den_cv_raw] = tfdata(cv.Gc, 'v');
num_cv = num_cv_raw(2:3) / den_cv_raw(1);
den_cv = den_cv_raw / den_cv_raw(1);

%% 4. KIEM CHUNG KHOP SO LIEU BUOC 3
assert(abs(ci.fz - 2679.5) < 2,     'Sai fzi vong dong so voi Buoc 3!');
assert(abs(ci.fp - 37320.5) < 20,   'Sai fpi vong dong so voi Buoc 3!');
assert(abs(ci.Kc - 2644.6) < 5,     'Sai Kci vong dong so voi Buoc 3!');

assert(abs(cv.fz - 7.674) < 0.05,   'Sai fzv vong ap so voi Buoc 3!');
assert(abs(cv.fp - 29.32) < 0.1,    'Sai fpv vong ap so voi Buoc 3!');
assert(abs(cv.Kc - 6.863) < 0.05,   'Sai Kcv vong ap so voi Buoc 3!');

%% ========================================================================
%  HAM CUC BO: TONG HOP BO BU LOAI 2 (DONG NHAT VOI ThietKe_BoBuLoai2_v1.m)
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
    Gc = Kc * Gc1;

    res.Gc = Gc;
    res.Kc = Kc;
    res.fz = fz;
    res.fp = fp;
end
