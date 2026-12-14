%% ========================================================================
%  BTL EE4331 - DE 35: BOOST PFC DUNG BO BU LOAI 2 (NHOM 7)
%  Ve do thi Bode ham truyen ha bac G_id(s) va G_vi(s) bang margin()
%  Muc dich: Phan tich dac tinh truoc bu -> dan sang yeu cau them Bo bu loai 2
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

% Tan so cat muc tieu de phan tich nhuoc diem truoc khi bu
fci = 10e3;             % Vong dong: f_ci = fs/10 = 10 kHz
fcv = 15;               % Vong ap:   f_cv = 15 Hz (<< 2*f_grid = 100 Hz)

%% 2. XAY DUNG 2 HAM TRUYEN HA BAC
s  = tf('s');
G_id = Vo / (s * L);                            % Doi tuong vong dong [A]
wp   = 2 / (R * C);                             % Tan so goc cuc vong ap [rad/s]
G_vi = (Us_rms / Vo) * (R / 2) / (1 + s / wp);  % Doi tuong vong ap [V/A]

%% 3. TINH VA IN BANG SO LIEU PHAN TICH RA COMMAND WINDOW
[Gm_i, Pm_i, ~, Wcp_i] = margin(G_id);
[Gm_v, Pm_v, ~, Wcp_v] = margin(G_vi);

[mag_i, ph_i] = bode(G_id, 2 * pi * fci);
mag_i = squeeze(mag_i); ph_i = squeeze(ph_i);

[mag_v, ph_v] = bode(G_vi, 2 * pi * fcv);
mag_v = squeeze(mag_v); ph_v = squeeze(ph_v);

fprintf('=== PHAN TICH HAM TRUYEN HA BAC TRUOC KHI BU ===\n');
fprintf('[1] Vong dong G_id(s) = %.0f / (%.1e*s)\n', Vo, L);
fprintf('    - Truoc bu : f_0dB = %.2f kHz | PM = %.1f deg | GM = Inf\n', ...
    Wcp_i / (2 * pi * 1e3), Pm_i);
fprintf('    - Tai f_ci = %.1f kHz : |G_id| = %.2f dB (%.2f A), Pha = %.1f deg\n', ...
    fci / 1e3, 20 * log10(mag_i), mag_i, ph_i);

fprintf('\n[2] Vong ap G_vi(s) = %.1f / (1 + s/%.2f)\n', (Us_rms / Vo) * (R / 2), wp);
fprintf('    - Truoc bu : f_p = %.2f Hz | G_vi(0) = %.2f dB | f_0dB = %.2f Hz | PM = %.1f deg | GM = Inf\n', ...
    wp / (2 * pi), 20 * log10((Us_rms / Vo) * (R / 2)), Wcp_v / (2 * pi), Pm_v);
fprintf('    - Tai f_cv = %.1f Hz : |G_vi| = %.2f dB (%.2f V/A), Pha = %.1f deg\n', ...
    fcv, 20 * log10(mag_v), mag_v, ph_v);

%% 4. VE 2 DO THI BODE RIENG BANG MARGIN() TRUC Hz
opts = bodeoptions('cstprefs');
opts.FreqUnits      = 'Hz';
opts.Grid           = 'on';
opts.Title.FontSize = 11;
opts.XLabel.FontSize = 10;
opts.YLabel.FontSize = 10;

% --- Hinh 1: Bode vong dong G_id(s) (100 Hz -> 1 MHz) ---
fig1 = figure('Name', 'Bode G_id(s) - Vong dong (Chua bu)', 'Color', 'w');
margin(G_id, {2 * pi * 100, 2 * pi * 1e6});
setoptions(gcr, opts);
if show_markers
    add_freq_markers(fig1, [fci, fs], {'f_{ci} = 10 kHz', 'f_s = 100 kHz'}, {'r', 'k'});
end

% --- Hinh 2: Bode vong ap G_vi(s) (0.1 Hz -> 1 kHz) ---
fig2 = figure('Name', 'Bode G_vi(s) - Vong ap (Chua bu)', 'Color', 'w');
margin(G_vi, {2 * pi * 0.1, 2 * pi * 1e3});
setoptions(gcr, opts);
if show_markers
    add_freq_markers(fig2, [fcv, 2 * f_grid], {'f_{cv} = 15 Hz', '2f_{luoi} = 100 Hz'}, {'r', 'k'});
end

%% ========================================================================
%  HAM CUC BO: KE DUONG MOC TAN SO PHAN TICH TREN DO THI MARGIN()
%  ========================================================================
function add_freq_markers(fig, freqs_Hz, labels, colors)
    drawnow;
    all_ax = findall(fig, 'Type', 'axes');

    % Chi lay 2 truc Bode (XScale = 'log'), bo qua cac truc an cua legend/watermark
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
