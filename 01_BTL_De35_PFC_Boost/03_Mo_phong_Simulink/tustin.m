clear; clc;

%% 1. DUNG LAI DOI TUONG & BO BU LIEN TUC TU BUOC 3
Us_rms = 220; Vo = 400; Po = 1000;
L = 1e-3; C = 820e-6; R = Vo^2 / Po;
s  = tf('s');
wp = 2 / (R * C);

G_id = Vo / (s * L);
G_vi = (Us_rms / Vo) * (R / 2) / (1 + s / wp);

Gci = design_type2(G_id, 6e3, 75);    % Vong dong so (hieu chinh bu tre so)
Gcv = design_type2(G_vi, 15,   45);   % Vong ap Buoc 3

%% 2. THONG SO NGOAI VI TMS320F28379D & 2 CHU KY TRICH MAU
Hv = 4095 / 500;      % 8.19 count/V   (Uo_max = 500 V)
Hi = 4095 / 20;       % 204.75 count/A (IL_max = 20 A)
Kd = 1 / 500;         % 0.002 count^-1 (Up-Down, TBPRD = 500)

Tsi = 1 / 100e3;      % 10 us  (100 kHz - vong dong)
Tsv = 1 / 5e3;        % 200 us (5 kHz = 20*Tsi - vong ap)

%% 3. HIEU CHINH NGOAI VI & GIAN DOAN HOA TUSTIN
Gci_eff = Gci / (Kd * Hi);            % vao e_i [count_i] -> ra CMPA [count_PWM]
Gcv_eff = Gcv * (Hi / Hv);            % vao e_v [count_v] -> ra I_ref [count_i]

Gci_z = c2d(Gci_eff, Tsi, 'tustin');
Gcv_z = c2d(Gcv_eff, Tsv, 'tustin');

in_sai_phan('Vong dong (Tsi = 10 us)',  Gci_z);
in_sai_phan('Vong ap   (Tsv = 200 us)', Gcv_z);

%% 4. KIEM CHUNG ON DINH (PM, GM, fc) TREN MIEN Z
zi = tf('z', Tsi);   zv = tf('z', Tsv);
Gid_z = c2d(G_id, Tsi, 'zoh');        % Doi tuong + ZOH (tre 0.5*Tsi)
Gvi_z = c2d(G_vi, Tsv, 'zoh');

Ti_z0 = Gci_z * (Kd * Hi) * Gid_z;    % Vong ho so (chi ZOH, tre ~0.5*Tsi)
Ti_z1 = Ti_z0 * (1 / zi);             % Vong ho so (+1 chu ky tre Shadow, tong ~1.5*Tsi)

Tv_z0 = Gcv_z * (Hv / Hi) * Gvi_z;
Tv_z1 = Tv_z0 * (1 / zv);

fprintf('\n=== KIEM CHUNG DO DU TRU PHA MIEN Z ===\n');
in_margin('Vong dong - ZOH (tre 0.5 Tsi)    ', Ti_z0);
in_margin('Vong dong - ZOH + z^-1 (1.5 Tsi) ', Ti_z1);
in_margin('Vong ap   - ZOH (tre 0.5 Tsv)    ', Tv_z0);
in_margin('Vong ap   - ZOH + z^-1 (1.5 Tsv) ', Tv_z1);

%% --- HAM PHU ---
function Gc = design_type2(G, fc_Hz, PM_deg)
    wc = 2*pi*fc_Hz;
    [mp, pp] = bode(G, wc); mp = squeeze(mp); pp = squeeze(pp);
    th = -90 + PM_deg - pp;
    k  = sqrt((1 + sind(th)) / (1 - sind(th)));
    s  = tf('s');
    Gc1 = (1/s) * (1 + s/(2*pi*fc_Hz/k)) / (1 + s/(2*pi*fc_Hz*k));
    [mc, ~] = bode(Gc1, wc);
    Gc = (1 / (squeeze(mc) * mp)) * Gc1;
end

function in_sai_phan(ten, Gz)
    [b, a] = tfdata(Gz, 'v');
    b = b / a(1); a = a / a(1);
    fprintf('\n[%s]\n', ten);
    fprintf('  y[k] = (%.6f)*y[k-1] + (%.6f)*y[k-2] + (%.6g)*e[k] + (%.6g)*e[k-1] + (%.6g)*e[k-2]\n', ...
        -a(2), -a(3), b(1), b(2), b(3));
end

function in_margin(nhan, Tz)
    [Gm, Pm, ~, Wcp] = margin(Tz);
    fprintf('  %s: fc = %8.2f Hz | PM = %6.2f deg | GM = %6.2f dB\n', ...
        nhan, Wcp/(2*pi), Pm, 20*log10(Gm));
end