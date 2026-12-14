%% ========================================================================
%  BTL EE4331 - DE 35: BOOST PFC DUNG BO BU LOAI 2 (NHOM 7)
%  Ve do thi Bode vong ho SAU BU G_ci(s)*G_id(s) va G_cv(s)*G_vi(s) bang margin()
%  Dong bo phong cach truc Hz voi Ve_Bode_Gid_Gvi_margin.m (Slide 14 & 16)
%  ========================================================================
clear; clc; close all;

%% 1. THONG SO DA CHOT (DE 35) & CO HIEN THI MOC TAN SO
show_markers = true;    % Doi thanh false neu muon giu 100% nguyen ban margin()

Us_rms = 220;           % Dien ap luoi danh dinh (Vrms)
Vo     = 400;           % Dien ap ra DC (V)
Po     = 1000;          % Cong suat dinh muc (W)
fs     = 100e3;         % Tan so dong cat (Hz)
f_grid = 50;            % Tan so luoi (Hz)
L      = 1.0e-3;        % Cuon cam (H)
C      = 820e-6;        % Tu dau ra (F)
R      = Vo^2 / Po;     % Tai tuong duong = 160 Ohm

% Chi tieu thiet ke Bo bu loai II (Slide 18 & 19)
fci = 10e3;   PMi = 60; % Vong dong: f_ci = 10 kHz, PM_i = 60 deg
fcv = 15;     PMv = 45; % Vong ap:   f_cv = 15 Hz,  PM_v = 45 deg

%% 2. DOI TUONG HA BAC & TONG HOP BO BU LOAI II
s    = tf('s');
G_id = Vo / (s * L);                            % Doi tuong vong dong [A]
wp   = 2 / (R * C);                             % Tan so goc cuc vong ap [rad/s]
G_vi = (Us_rms / Vo) * (R / 2) / (1 + s / wp);  % Doi tuong vong ap [V/A]

ci = design_type2(G_id, fci, PMi);
cv = design_type2(G_vi, fcv, PMv);

G_ho_i = ci.Gc * G_id;  % Ham truyen vong ho dong dien sau bu
G_ho_v = cv.Gc * G_vi;  % Ham truyen vong ho dien ap sau bu

%% 3. TINH VA IN BANG KIEM CHUNG SAU BU RA COMMAND WINDOW
[Gm_i, Pm_i, ~, Wcp_i] = margin(G_ho_i);
[Gm_v, Pm_v, ~, Wcp_v] = margin(G_ho_v);

[mag_ci_fs,   ~] = bode(ci.Gc,  2 * pi * fs);
[mag_ho_i_fs, ~] = bode(G_ho_i, 2 * pi * fs);
[mag_cv_100,  ~] = bode(cv.Gc,  2 * pi * (2 * f_grid));
[mag_ho_v_100,~] = bode(G_ho_v, 2 * pi * (2 * f_grid));

mag_ci_fs    = squeeze(mag_ci_fs);
mag_ho_i_fs  = squeeze(mag_ho_i_fs);
mag_cv_100   = squeeze(mag_cv_100);
mag_ho_v_100 = squeeze(mag_ho_v_100);

fprintf('=== KIEM CHUNG BODE VONG HO SAU BU LOAI II ===\n');
fprintf('[1] Vong dong G_ci(s)*G_id(s):\n');
fprintf('    - Bo bu    : f_zi = %.2f kHz, f_pi = %.2f kHz, K_ci = %.2f\n', ...
    ci.fz / 1e3, ci.fp / 1e3, ci.Kc);
fprintf('    - Sau bu   : f_ci = %.2f kHz | PM = %.2f deg | GM = %.2f (Inf neu khong cat -180 deg)\n', ...
    Wcp_i / (2 * pi * 1e3), Pm_i, Gm_i);
fprintf('    - Tai f_s = 100 kHz: |G_ci| = %.2f dB, |G_ci*G_id| = %.2f dB\n', ...
    20 * log10(mag_ci_fs), 20 * log10(mag_ho_i_fs));

fprintf('\n[2] Vong ap G_cv(s)*G_vi(s):\n');
fprintf('    - Bo bu    : f_zv = %.2f Hz, f_pv = %.2f Hz, K_cv = %.3f\n', ...
    cv.fz, cv.fp, cv.Kc);
fprintf('    - Sau bu   : f_cv = %.2f Hz  | PM = %.2f deg | GM = %.2f\n', ...
    Wcp_v / (2 * pi), Pm_v, Gm_v);
fprintf('    - Tai 2*f_luoi = 100 Hz: |G_cv| = %.2f dB, |G_cv*G_vi| = %.2f dB\n', ...
    20 * log10(mag_cv_100), 20 * log10(mag_ho_v_100));

%% 4. VE 2 DO THI BODE SAU BU BANG MARGIN() TRUC Hz (GIU TIEU DE Gm/Pm)
% --- Hinh 1: Bode vong ho dong dien sau bu (100 Hz -> 1 MHz) ---
fig1 = figure('Name', 'Bode sau bu G_ci(s)*G_id(s) - Vong dong', 'Color', 'w');
margin(G_ho_i, {2 * pi * 100, 2 * pi * 1e6});
setoptions(gcr, 'FreqUnits', 'Hz', 'Grid', 'on');
if show_markers
    add_freq_markers(fig1, [fci, fs], {'f_{ci} = 10 kHz', 'f_s = 100 kHz'}, {'r', 'k'});
end

% --- Hinh 2: Bode vong ho dien ap sau bu (0.1 Hz -> 1 kHz) ---
fig2 = figure('Name', 'Bode sau bu G_cv(s)*G_vi(s) - Vong ap', 'Color', 'w');
margin(G_ho_v, {2 * pi * 0.1, 2 * pi * 1e3});
setoptions(gcr, 'FreqUnits', 'Hz', 'Grid', 'on');
if show_markers
    add_freq_markers(fig2, [fcv, 2 * f_grid], {'f_{cv} = 15 Hz', '2f_{luoi} = 100 Hz'}, {'r', 'k'});
end

%% ========================================================================
%  CAC HAM CUC BO
%  ========================================================================
function res = design_type2(G, fc_Hz, PM_deg)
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

function add_freq_markers(fig, freqs_Hz, labels, colors)
    drawnow;
    all_ax = findall(fig, 'Type', 'axes');

    % Chi lay 2 truc Bode (XScale = 'log'), bo qua truc an cua legend/watermark
    bode_ax = gobjects(0);
    for k = 1:numel(all_ax)
        if strcmp(get(all_ax(k), 'XScale'), 'log')
            bode_ax(end + 1) = all_ax(k); %#ok<AGROW>
        end
    end
    if isempty(bode_ax), return; end

    % Tim truc bien do (truc o phia tren co Position(2) lon hon)
    pos_y = arrayfun(@(a) a.Position(2), bode_ax);
    [~, idx_top] = max(pos_y);
    ax_mag = bode_ax(idx_top);

    for k = 1:numel(bode_ax)
        for m = 1:numel(freqs_Hz)
            if bode_ax(k) == ax_mag
                xline(bode_ax(k), freqs_Hz(m), '--', labels{m}, ...
                    'Color', colors{m}, 'LineWidth', 1.1, ...
                    'LabelVerticalAlignment', 'bottom', ...
                    'LabelHorizontalAlignment', 'left');
            else
                xline(bode_ax(k), freqs_Hz(m), '--', ...
                    'Color', colors{m}, 'LineWidth', 1.1);
            end
        end
    end
end
