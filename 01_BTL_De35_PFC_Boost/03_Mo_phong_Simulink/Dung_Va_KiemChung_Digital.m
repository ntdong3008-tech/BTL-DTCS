%% ========================================================================
%  BTL EE4331 - DE 35: BOOST PFC DUNG BO BU LOAI 2 (NHOM 7)
%  Buoc 5 - Chang 5.6: Tu dong dung & kiem chung PFC_BU2_Digital.slx
%  Chip muc tieu: TI TMS320F28379D (ADC 12-bit 0-3.0V, ePWM 100MHz Up-Down)
%  ========================================================================
clear; clc; close all;

proj_dir = fileparts(mfilename('fullpath'));
cd(proj_dir);
run(fullfile(proj_dir, 'ThamSo_PFC_BU2.m'));

%% 1. MO & CHINH SUA MO HINH PFC_BU2_Digital.slx
bdclose all;
mdl = 'PFC_BU2_Digital';
slx_file = fullfile(proj_dir, [mdl '.slx']);
assert(isfile(slx_file), 'Khong tim thay file %s!', slx_file);
load_system(slx_file);

% Kiem tra gia tri dat ap dang count (Vo_ref * 4095 / 500 = 3276)
set_param([mdl '/Constant'], 'Value', 'round(Vo_ref * 4095 / 500)');
set_param([mdl '/Scope'], 'NumInputPorts', '4');

% Xoa day cua cac khoi dieu khien tuong tu cu & khoi so (neu chay lai)
old_blocks = {'Gcv_Type2', 'Gci_Type2', 'Saturation', 'PWM', ...
              'ADC_Uo', 'ADC_IL', 'ZOH_sin', 'Gcv_z', 'RateTrans_v2i', ...
              'Gci_z', 'DPWM_UpDown', 'Gain_Kd', 'Mux_DPWM', 'Scope_DPWM'};
for k = 1:numel(old_blocks)
    blk_path = [mdl '/' old_blocks{k}];
    if ~isempty(find_system(mdl, 'SearchDepth', 1, 'Name', old_blocks{k}))
        delete_all_lines_of_block(blk_path);
        delete_block(blk_path);
    end
end

% Xoa cac day vao/ra cu co the con sot tren cac cong can noi lai
delete_port_line([mdl '/Sum'],      'Inport',  2);
delete_port_line([mdl '/Sum'],      'Outport', 1);
delete_port_line([mdl '/Product'],  'Inport',  1);
delete_port_line([mdl '/Product'],  'Inport',  2);
delete_port_line([mdl '/Product'],  'Outport', 1);
delete_port_line([mdl '/Sum1'],     'Inport',  1);
delete_port_line([mdl '/Sum1'],     'Inport',  2);
delete_port_line([mdl '/Sum1'],     'Outport', 1);
delete_port_line([mdl '/Mach luc'], 'Inport',  1);
delete_port_line([mdl '/Mach luc'], 'Outport', 5);
delete_port_line([mdl '/Scope'],    'Inport',  4);

% Sap xep lai toa do cac khoi goc cho gon, khong chong cheo
set_param([mdl '/Constant'], 'Position', [-30, 175, 10, 205]);
set_param([mdl '/Sum'],      'Position', [70, 180, 90, 200]);
set_param([mdl '/Product'],  'Position', [330, 180, 360, 220]);
set_param([mdl '/Sum1'],     'Position', [390, 190, 410, 210]);
set_param([mdl '/Mach luc'], 'Position', [720, 145, 795, 245]);
set_param([mdl '/Gain'],     'Position', [835, 185, 855, 205]);
set_param([mdl '/Mux'],      'Position', [880, 186, 885, 224]);
set_param([mdl '/Scope'],    'Position', [975, 143, 1045, 227]);

%% 2. TAO CAC KHOI DIEU KHIEN SO CHUAN TMS320F28379D (ECEN 5807 Design #2)
% 2.1 Subsystem ADC_Uo (Hv = 4095/500, 12-bit, Tsv = 200 us)
build_adc_subsystem([mdl '/ADC_Uo'], [360, 310, 460, 355], ...
    'Uo', 'Uo_cnt', '4095/500', '200e-6', '');

% 2.2 Subsystem ADC_IL (Hi = 4095/20, 12-bit, Tsi = 10 us, tre tinh toan td1 = 1.5 us)
build_adc_subsystem([mdl '/ADC_IL'], [520, 260, 620, 305], ...
    'IL', 'IL_cnt', '4095/20', '10e-6', '1.5e-6');

% 2.3 ZOH_sin cho tin hieu dong pha |sin(theta)| (Tsi = 10 us)
add_block('simulink/Discrete/Zero-Order Hold', [mdl '/ZOH_sin'], ...
    'Position', [260, 225, 295, 255], 'SampleTime', '10e-6');

% 2.4 Bo bu dien ap so Gcv_z (MATLAB Function, Tsv = 200 us)
add_block('simulink/User-Defined Functions/MATLAB Function', [mdl '/Gcv_z'], ...
    'Position', [130, 165, 230, 215]);
script_v = sprintf([ ...
    'function y = Gcv_digital(e)\n' ...
    'persistent y1 y2 e1 e2\n' ...
    'if isempty(y1)\n' ...
    '    y1 = 0; y2 = 0; e1 = 0; e2 = 0;\n' ...
    'end\n' ...
    'y = 1.963821*y1 - 0.963821*y2 + 0.0646816*e + 0.000620746*e1 - 0.0640608*e2;\n' ...
    'if y > 2457\n' ...
    '    y = 2457;\n' ...
    'elseif y < 0\n' ...
    '    y = 0;\n' ...
    'end\n' ...
    'y2 = y1; y1 = y; e2 = e1; e1 = e;\n' ...
    'end\n']);
set_matlab_fcn_script(mdl, 'Gcv_z', script_v);

% 2.5 Rate Transition (200 us -> 10 us)
add_block('simulink/Signal Attributes/Rate Transition', [mdl '/RateTrans_v2i'], ...
    'Position', [255, 175, 295, 205], ...
    'OutPortSampleTimeOpt', 'Specify', 'OutPortSampleTime', '10e-6', ...
    'Deterministic', 'off', 'Integrity', 'on');

% 2.6 Bo bu dong dien so Gci_z (MATLAB Function, fci = 10 kHz, PMi = 60 deg, Tsi = 10 us)
add_block('simulink/User-Defined Functions/MATLAB Function', [mdl '/Gci_z'], ...
    'Position', [440, 175, 540, 225]);
script_i = sprintf([ ...
    'function cmpa = Gci_digital(e)\n' ...
    'persistent y1 y2 e1 e2\n' ...
    'if isempty(y1)\n' ...
    '    y1 = 0; y2 = 0; e1 = 0; e2 = 0;\n' ...
    'end\n' ...
    'y = 0.920616*y1 + 0.079384*y2 + 0.224446*e + 0.0348533*e1 - 0.189593*e2;\n' ...
    'if y > 475\n' ...
    '    y = 475;\n' ...
    'elseif y < 5\n' ...
    '    y = 5;\n' ...
    'end\n' ...
    'y2 = y1; y1 = y; e2 = e1; e1 = e;\n' ...
    'cmpa = round(y);\n' ...
    'end\n']);
set_matlab_fcn_script(mdl, 'Gci_z', script_i);

% 2.7 Subsystem DPWM_UpDown (TBPRD = 500, Up-Down 100 kHz, nap Shadow tai CTR = 0)
build_dpwm_subsystem([mdl '/DPWM_UpDown'], [575, 165, 675, 235]);

% 2.8 Gain_Kd, Mux_DPWM, Scope_DPWM
add_block('simulink/Math Operations/Gain', [mdl '/Gain_Kd'], ...
    'Position', [735, 65, 780, 95], 'Gain', '1/500');
add_block('simulink/Signal Routing/Mux', [mdl '/Mux_DPWM'], ...
    'Position', [790, 10, 795, 50], 'Inputs', '2');
add_block('simulink/Sinks/Scope', [mdl '/Scope_DPWM'], ...
    'Position', [840, 14, 875, 46]);

%% 3. NOI DAY CAP NHAT TOAN MO HINH
ensure_line(mdl, 'Constant/1',    'Sum/1');
ensure_line(mdl, 'Mach luc/1',    'ADC_Uo/1');
ensure_line(mdl, 'ADC_Uo/1',      'Sum/2');
ensure_line(mdl, 'Sum/1',         'Gcv_z/1');
ensure_line(mdl, 'Gcv_z/1',       'RateTrans_v2i/1');
ensure_line(mdl, 'RateTrans_v2i/1','Product/1');
ensure_line(mdl, 'Mach luc/5',    'ZOH_sin/1');
ensure_line(mdl, 'ZOH_sin/1',     'Product/2');
ensure_line(mdl, 'Product/1',     'Sum1/1');
ensure_line(mdl, 'Mach luc/2',    'ADC_IL/1');
ensure_line(mdl, 'ADC_IL/1',      'Sum1/2');
ensure_line(mdl, 'Sum1/1',        'Gci_z/1');
ensure_line(mdl, 'Gci_z/1',       'DPWM_UpDown/1');
ensure_line(mdl, 'DPWM_UpDown/1', 'Mach luc/1');
ensure_line(mdl, 'DPWM_UpDown/2', 'Gain_Kd/1');
ensure_line(mdl, 'Gain_Kd/1',     'Scope/4');
ensure_line(mdl, 'DPWM_UpDown/2', 'Mux_DPWM/1');
ensure_line(mdl, 'DPWM_UpDown/3', 'Mux_DPWM/2');
ensure_line(mdl, 'Mux_DPWM/1',    'Scope_DPWM/1');

% Kiem chung script ben trong 2 khoi MATLAB Function truoc khi luu
rt = sfroot;
ch_v = rt.find('-isa', 'Stateflow.EMChart', 'Path', [mdl '/Gcv_z']);
ch_i = rt.find('-isa', 'Stateflow.EMChart', 'Path', [mdl '/Gci_z']);
assert(~isempty(ch_v) && contains(ch_v.Script, '1.963821'), 'Loi gan script cho Gcv_z!');
assert(~isempty(ch_i) && contains(ch_i.Script, '0.920616'), 'Loi gan script cho Gci_z!');

save_system(mdl);
fprintf('Da luu sach mo hinh %s.slx.\n\n', mdl);

%% 4. CHAY KIEM CHUNG DINH LUONG & SO SANH VOI NGUYEN LY (PFC_BU2.slx)
% 4.1 Bat logging tam thoi tren PFC_BU2_Digital (khong ghi de file da luu)
enable_port_logging([mdl '/Mach luc'],    1, 'dig_uo');
enable_port_logging([mdl '/Mach luc'],    2, 'dig_iL');
enable_port_logging([mdl '/Mach luc'],    3, 'dig_is');
enable_port_logging([mdl '/Mach luc'],    4, 'dig_us');
enable_port_logging([mdl '/DPWM_UpDown'], 2, 'dig_cmpa');
enable_port_logging([mdl '/DPWM_UpDown'], 3, 'dig_carrier');

fprintf('Dang chay mo phong so %s (0 -> 0.35 s)...\n', mdl);
tic;
sim_dig = sim(mdl, 'ReturnWorkspaceOutputs', 'on', ...
    'SignalLogging', 'on', 'SignalLoggingName', 'logsout');
t_dig_run = toc;
fprintf('Hoan thanh %s trong %.2f s.\n', mdl, t_dig_run);
close_system(mdl, 0);

% 4.2 Chay mo phong nguyen ly PFC_BU2.slx tren cung kich ban de doi chieu
mdl_ana = 'PFC_BU2';
load_system(fullfile(proj_dir, [mdl_ana '.slx']));
enable_port_logging([mdl_ana '/Mach luc'], 1, 'ana_uo');
enable_port_logging([mdl_ana '/Mach luc'], 2, 'ana_iL');
enable_port_logging([mdl_ana '/Mach luc'], 3, 'ana_is');
enable_port_logging([mdl_ana '/Mach luc'], 4, 'ana_us');

fprintf('Dang chay mo phong nguyen ly %s (0 -> 0.35 s)...\n', mdl_ana);
tic;
sim_ana = sim(mdl_ana, 'ReturnWorkspaceOutputs', 'on', ...
    'SignalLogging', 'on', 'SignalLoggingName', 'logsout');
t_ana_run = toc;
fprintf('Hoan thanh %s trong %.2f s.\n\n', mdl_ana, t_ana_run);
close_system(mdl_ana, 0);

%% 5. PHAN TICH CHI TIEU XAC LAP (0.25s - 0.35s) & KIEM TRA CMPA
ts_dig_uo  = get_logged_ts(sim_dig, 'dig_uo');
ts_dig_iL  = get_logged_ts(sim_dig, 'dig_iL');
ts_dig_is  = get_logged_ts(sim_dig, 'dig_is');
ts_dig_us  = get_logged_ts(sim_dig, 'dig_us');
ts_cmpa    = get_logged_ts(sim_dig, 'dig_cmpa');
ts_carrier = get_logged_ts(sim_dig, 'dig_carrier');

ts_ana_uo  = get_logged_ts(sim_ana, 'ana_uo');
ts_ana_iL  = get_logged_ts(sim_ana, 'ana_iL');
ts_ana_is  = get_logged_ts(sim_ana, 'ana_is');
ts_ana_us  = get_logged_ts(sim_ana, 'ana_us');

m_ana = analyze_steady_state(ts_ana_uo, ts_ana_iL, ts_ana_is, ts_ana_us, fs);
m_dig = analyze_steady_state(ts_dig_uo, ts_dig_iL, ts_dig_is, ts_dig_us, fs);

% Kiem tra CMPA o xac lap: gia tri nguyen nam trong [5, 475]
idx_cmpa_ss = ts_cmpa.Time >= 0.25 & ts_cmpa.Time <= 0.35;
cmpa_ss = ts_cmpa.Data(idx_cmpa_ss);
cmpa_int_err = max(abs(cmpa_ss - round(cmpa_ss)));
cmpa_min = min(cmpa_ss);
cmpa_max = max(cmpa_ss);

fprintf('========================================================================\n');
fprintf('  BANG SO SANH NGUYEN LY (PFC_BU2) VS. DIEU KHIEN SO (PFC_BU2_Digital)\n');
fprintf('========================================================================\n');
fprintf('%-28s | %-15s | %-15s | %-12s\n', 'Chi tieu (0.25 - 0.35 s)', 'Nguyen ly', 'Dieu khien so', 'Yeu cau');
fprintf('------------------------------------------------------------------------\n');
fprintf('%-28s | %10.2f V    | %10.2f V    | 397 - 403 V\n', 'Dien ap ra TB Vo_avg',     m_ana.Vo_avg,     m_dig.Vo_avg);
fprintf('%-28s | %10.2f V    | %10.2f V    | <= 10 V\n',     'Dap mach ap dVo_pp',       m_ana.dVo_pp,     m_dig.dVo_pp);
fprintf('%-28s | %10.2f A    | %10.2f A    | ~1.00 A\n',     'Dap mach dong diL_pp_max', m_ana.diL_pp_max, m_dig.diL_pp_max);
fprintf('%-28s | %10.5f      | %10.5f      | >= 0.99\n',     'He so cong suat PF',      m_ana.PF,         m_dig.PF);
fprintf('%-28s | %10.5f      | %10.5f      | ~ 1.0\n',       'DPF (cos phi_1)',          m_ana.DPF,        m_dig.DPF);
fprintf('%-28s | %10.2f %%    | %10.2f %%    | < 5 %%\n',     'THDi (bac 2..40, IEC)',    m_ana.THDi_40,    m_dig.THDi_40);
fprintf('%-28s | %10.2f %%    | %10.2f %%    | -\n',         'THDi (duoi 50 kHz)',       m_ana.THDi_sub,   m_dig.THDi_sub);
fprintf('%-28s | %10.2f V    | %10.2f V    | -\n',         'Dinh qua do u_o max',      m_ana.Vo_peak,    m_dig.Vo_peak);
fprintf('------------------------------------------------------------------------\n');
fprintf('Kiem tra thanh ghi CMPA (xac lap): min = %.0f, max = %.0f, sai so nguyen = %.2e\n\n', ...
    cmpa_min, cmpa_max, cmpa_int_err);

assert(m_dig.Vo_avg > 397 && m_dig.Vo_avg < 403, 'Vo_avg so lech qua +-3 V so voi 400 V!');
assert(m_dig.PF >= 0.99,                         'PF so khong dat >= 0.99!');
assert(m_dig.THDi_40 < 5.0,                      'THDi so (bac 2..40) vuot qua 5%%!');
assert(cmpa_int_err < 1e-9 && cmpa_min >= 5 && cmpa_max <= 475, 'CMPA khong phai so nguyen trong [5, 475]!');

%% 6. VE VA XUAT HINH SO SANH NGUYEN LY VS. SO + ZOOM XUNG NHIP DPWM (300 DPI)
fig_dir = fullfile(proj_dir, 'figures');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

fig8 = figure('Visible', 'off', 'Color', 'w', 'Position', [80, 60, 920, 760]);

% Subplot 1: Dien ap ra u_o(t) (0 -> 0.35 s)
subplot(3, 1, 1);
plot(ts_ana_uo.Time, ts_ana_uo.Data, 'b-',  'LineWidth', 1.4); hold on; grid on; box on;
plot(ts_dig_uo.Time, ts_dig_uo.Data, 'r--', 'LineWidth', 1.3);
yline(Vo_ref, ':k', 'LineWidth', 1.0);
set(gca, 'FontName', 'Arial', 'FontSize', 10);
ylabel('u_o [V]'); xlim([0 0.35]); ylim([220 440]);
title(sprintf('So sanh dap ung dien ap ra u_o(t)  |  Nguyen ly: %.2f V  vs.  So (F28379D): %.2f V', ...
    m_ana.Vo_avg, m_dig.Vo_avg));
legend({'Nguyen ly (lien tuc)', 'Dieu khien so (TMS320F28379D)', 'Dat 400 V'}, ...
    'Location', 'southeast', 'FontSize', 9);

% Subplot 2: Dong dien luoi xac lap i_s(t) (0.29 -> 0.35 s)
subplot(3, 1, 2);
t_g = (0.29:1e-6:0.35)';
is_ana_g = local_interp_ts(ts_ana_is, t_g);
is_dig_g = local_interp_ts(ts_dig_is, t_g);
us_dig_g = local_interp_ts(ts_dig_us, t_g);

yyaxis left;
plot(t_g, is_ana_g, 'b-',  'LineWidth', 1.5); hold on;
plot(t_g, is_dig_g, 'r--', 'LineWidth', 1.3);
ylabel('i_s [A]'); ylim([-8 8]);
yyaxis right;
plot(t_g, us_dig_g, ':', 'Color', [0.35 0.35 0.35], 'LineWidth', 1.1);
ylabel('u_s [V]'); ylim([-360 360]);
grid on; box on; set(gca, 'FontName', 'Arial', 'FontSize', 10);
xlim([0.29 0.35]);
title(sprintf('Dong luoi xac lap  |  Nguyen ly: PF=%.4f, THD=%.2f%%  vs.  So: PF=%.4f, THD=%.2f%%', ...
    m_ana.PF, m_ana.THDi_40, m_dig.PF, m_dig.THDi_40));
legend({'i_s Nguyen ly', 'i_s Dieu khien so', 'u_s luoi'}, 'Location', 'northeast', 'FontSize', 9);

% Subplot 3: Zoom 50 us xung nhip CMPA tren suon doc sin (0.33100..0.33105 s) cat song mang 0..500
subplot(3, 1, 3);
idx_z = ts_cmpa.Time >= 0.33100 & ts_cmpa.Time <= 0.33105;
idx_c = ts_carrier.Time >= 0.33100 & ts_carrier.Time <= 0.33105;
plot(ts_carrier.Time(idx_c)*1e6, ts_carrier.Data(idx_c), 'Color', [0.2 0.55 0.2], 'LineWidth', 1.2); hold on;
stairs(ts_cmpa.Time(idx_z)*1e6, ts_cmpa.Data(idx_z), 'r-', 'LineWidth', 1.6);
grid on; box on; set(gca, 'FontName', 'Arial', 'FontSize', 10);
xlabel('Thoi gian t [\mus]'); ylabel('Gia tri dem [count]');
xlim([331000 331050]); ylim([0 520]);
title('Zoom 50 \mus (Design #2: f_{ci}=10 kHz, t_{d1}=1.5 \mus): Song mang 0..500 & CMPA nap tai CTR = 0');
legend({'Song mang tam giac (0..500)', 'CMPA (cap nhat dong bo moi 10 \mus)'}, 'Location', 'northeast', 'FontSize', 9);

out_png = fullfile(fig_dir, 'fig8_sosanh_nguyenly_vs_so.png');
exportgraphics(fig8, out_png, 'Resolution', 300);
close(fig8);
fprintf('Da xuat hinh so sanh tai: %s\n', out_png);
open_system(slx_file);

%% ========================================================================
%  CAC HAM HO TRO XAY DUNG SIMULINK & PHAN TICH TIN HIEU
%  ========================================================================
function delete_all_lines_of_block(blk_path)
    lh = get_param(blk_path, 'LineHandles');
    parent = get_param(blk_path, 'Parent');
    fields = {'Inport', 'Outport', 'Enable', 'Trigger', 'State', 'LConn', 'RConn'};
    for i = 1:numel(fields)
        hs = lh.(fields{i});
        for j = 1:numel(hs)
            if hs(j) > 0 && ishandle(hs(j))
                try
                    delete_line(hs(j));
                catch
                end
            end
        end
    end
    unused = find_system(parent, 'SearchDepth', 1, 'FindAll', 'on', 'Type', 'line', 'Connected', 'off');
    for k = 1:numel(unused)
        try
            delete_line(unused(k));
        catch
        end
    end
end

function delete_port_line(blk_path, port_kind, port_idx)
    lh = get_param(blk_path, 'LineHandles');
    hs = lh.(port_kind);
    if numel(hs) >= port_idx && hs(port_idx) > 0 && ishandle(hs(port_idx))
        delete_line(hs(port_idx));
    end
end

function ensure_line(sys, src_port, dst_port)
    parts = strsplit(dst_port, '/');
    dst_blk = [sys '/' parts{1}];
    dst_idx = str2double(parts{2});
    lh = get_param(dst_blk, 'LineHandles');
    if numel(lh.Inport) >= dst_idx && lh.Inport(dst_idx) > 0 && ishandle(lh.Inport(dst_idx))
        return;
    end
    add_line(sys, src_port, dst_port, 'autorouting', 'on');
end

function build_adc_subsystem(sub_path, pos, in_name, out_name, gain_expr, ts_expr, td_expr)
    add_block('simulink/Ports & Subsystems/Subsystem', sub_path, ...
        'Position', pos, 'Orientation', 'left');
    % Xoa day mac dinh In1 -> Out1
    lines = find_system(sub_path, 'SearchDepth', 1, 'FindAll', 'on', 'Type', 'line');
    for k = 1:numel(lines)
        delete_line(lines(k));
    end
    set_param([sub_path '/In1'],  'Name', in_name,  'Position', [20, 53, 50, 67]);
    set_param([sub_path '/Out1'], 'Name', out_name, 'Position', [500, 53, 530, 67]);

    add_block('simulink/Math Operations/Gain', [sub_path '/Gain_H'], ...
        'Position', [170, 42, 235, 78], 'Gain', gain_expr);
    add_block('simulink/Discontinuities/Saturation', [sub_path '/Sat_12bit'], ...
        'Position', [270, 45, 300, 75], 'LowerLimit', '0', 'UpperLimit', '4095');
    add_block('simulink/Discontinuities/Quantizer', [sub_path '/Quant_1LSB'], ...
        'Position', [340, 45, 370, 75], 'QuantizationInterval', '1');
    add_block('simulink/Discrete/Zero-Order Hold', [sub_path '/ZOH_ADC'], ...
        'Position', [410, 45, 445, 75], 'SampleTime', ts_expr);

    if ~isempty(td_expr)
        add_block('simulink/Continuous/Transport Delay', [sub_path '/Delay_td1'], ...
            'Position', [95, 45, 125, 75], 'DelayTime', td_expr, 'InitialOutput', '0');
        add_line(sub_path, [in_name '/1'], 'Delay_td1/1', 'autorouting', 'on');
        add_line(sub_path, 'Delay_td1/1',  'Gain_H/1',    'autorouting', 'on');
    else
        add_line(sub_path, [in_name '/1'], 'Gain_H/1',    'autorouting', 'on');
    end
    add_line(sub_path, 'Gain_H/1',     'Sat_12bit/1',  'autorouting', 'on');
    add_line(sub_path, 'Sat_12bit/1',  'Quant_1LSB/1', 'autorouting', 'on');
    add_line(sub_path, 'Quant_1LSB/1', 'ZOH_ADC/1',    'autorouting', 'on');
    add_line(sub_path, 'ZOH_ADC/1',    [out_name '/1'],'autorouting', 'on');
end

function build_dpwm_subsystem(sub_path, pos)
    add_block('simulink/Ports & Subsystems/Subsystem', sub_path, 'Position', pos);
    lines = find_system(sub_path, 'SearchDepth', 1, 'FindAll', 'on', 'Type', 'line');
    for k = 1:numel(lines)
        delete_line(lines(k));
    end
    set_param([sub_path '/In1'],  'Name', 'CMPA', 'Position', [30, 53, 60, 67]);
    set_param([sub_path '/Out1'], 'Name', 'Gate', 'Position', [420, 63, 450, 77]);

    add_block('simulink/Ports & Subsystems/Out1', [sub_path '/CMPA_d'], ...
        'Position', [420, 18, 450, 32]);
    add_block('simulink/Ports & Subsystems/Out1', [sub_path '/Carrier'], ...
        'Position', [420, 138, 450, 152]);

    add_block('simulink/Sources/Repeating Sequence', [sub_path '/Carrier_Tri'], ...
        'Position', [115, 115, 150, 145], ...
        'rep_seq_t', '[0 5e-6 10e-6]', 'rep_seq_y', '[0 500 0]');
    add_block('simulink/Logic and Bit Operations/Relational Operator', [sub_path '/Comp_GE'], ...
        'Position', [240, 52, 270, 88], 'Operator', '>=', 'ZeroCross', 'on');
    add_block('simulink/Signal Attributes/Data Type Conversion', [sub_path '/To_Double'], ...
        'Position', [320, 56, 375, 84], 'OutDataTypeStr', 'double');

    add_line(sub_path, 'CMPA/1',        'Comp_GE/1',   'autorouting', 'on');
    add_line(sub_path, 'CMPA/1',        'CMPA_d/1',    'autorouting', 'on');
    add_line(sub_path, 'Carrier_Tri/1', 'Comp_GE/2',   'autorouting', 'on');
    add_line(sub_path, 'Carrier_Tri/1', 'Carrier/1',   'autorouting', 'on');
    add_line(sub_path, 'Comp_GE/1',     'To_Double/1', 'autorouting', 'on');
    add_line(sub_path, 'To_Double/1',   'Gate/1',      'autorouting', 'on');
end

function set_matlab_fcn_script(mdl, blk_name, script_str)
    rt = sfroot;
    ch = rt.find('-isa', 'Stateflow.EMChart', 'Path', [mdl '/' blk_name]);
    assert(~isempty(ch), 'Khong tim thay Stateflow.EMChart cho %s/%s!', mdl, blk_name);
    ch.Script = script_str;
end

function enable_port_logging(blk_path, port_idx, sig_name)
    ph = get_param(blk_path, 'PortHandles');
    p = ph.Outport(port_idx);
    set_param(p, 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', sig_name);
end

function ts = get_logged_ts(sim_out, sig_name)
    logs = sim_out.get('logsout');
    el = logs.getElement(sig_name);
    ts = el.Values;
end

function res = analyze_steady_state(ts_uo, ts_iL, ts_is, ts_us, fs)
    t_start = 0.25; t_end = 0.35; dt = 1e-6;
    N = round((t_end - t_start) / dt);
    t_u = t_start + (0:N-1)' * dt;

    uo_u = local_interp_ts(ts_uo, t_u);
    is_u = local_interp_ts(ts_is, t_u);
    us_u = local_interp_ts(ts_us, t_u);

    res.Vo_avg  = mean(uo_u);
    res.dVo_pp  = max(uo_u) - min(uo_u);
    res.Vo_peak = max(ts_uo.Data);

    Us_rms_m = sqrt(mean(us_u.^2));
    Is_rms_m = sqrt(mean(is_u.^2));
    P_in     = mean(us_u .* is_u);
    S_in     = Us_rms_m * Is_rms_m;
    res.PF   = P_in / S_in;

    Y_is = fft(is_u) / (N / 2);
    Y_us = fft(us_u) / (N / 2);
    k_fund = 5; bin1 = 1 + k_fund;
    Is1_mag = abs(Y_is(bin1));
    res.DPF = cos(angle(Y_us(bin1)) - angle(Y_is(bin1)));

    bins_40  = 1 + (2:40) * k_fund;
    bins_sub = 1 + (2:999) * k_fund;
    res.THDi_40  = 100 * sqrt(sum(abs(Y_is(bins_40)).^2))  / Is1_mag;
    res.THDi_sub = 100 * sqrt(sum(abs(Y_is(bins_sub)).^2)) / Is1_mag;

    % Do dap mach dong cuon cam quanh dinh luoi (0.3345..0.3355 s)
    t_raw = ts_iL.Time; iL_raw = ts_iL.Data;
    idx_pk = find(t_raw >= 0.3345 & t_raw <= 0.3355);
    t_pk = t_raw(idx_pk); iL_pk = iL_raw(idx_pk);
    Ts_sw = 1 / fs;
    n_sw = floor((t_pk(end) - t_pk(1)) / Ts_sw);
    diL_sw = zeros(n_sw, 1);
    for m = 1:n_sw
        ta = t_pk(1) + (m-1)*Ts_sw;
        tb = ta + Ts_sw;
        seg = iL_pk(t_pk >= ta & t_pk <= tb);
        if numel(seg) >= 2
            diL_sw(m) = max(seg) - min(seg);
        end
    end
    res.diL_pp_max = max(diL_sw);
end

function y_u = local_interp_ts(ts_obj, t_u)
    [t_uniq, ia] = unique(ts_obj.Time, 'stable');
    d_uniq = ts_obj.Data(ia);
    y_u = interp1(t_uniq, d_uniq, t_u, 'linear');
end
