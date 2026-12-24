% Detailed Visualization of SCR I-V Characteristics (Page 4)
clear; clc; close all;

% --- 1. Define Key Device Parameters (Illustrative Values) ---
V_BO = 100;          % Forward Breakover Voltage (V)
V_RBO = -100;        % Reverse Breakover Voltage (-V_BO) (V)
V_trig = 45;         % Trigger voltage when Gate Current I_G > 0 (V)
I_H = 0.15;          % Holding Current (A)
I_L = 0.30;          % Latching Current (A)
V_on_base = 1.0;     % Forward ON-state knee voltage (V)
R_on = 0.8;          % Dynamic ON-state resistance (Ohms)

% --- 2. Generate Curve Segments ---
% A. Forward Blocking (I_G = 0)
v_fb = linspace(0, V_BO, 200);
i_fb = 0.02 * (v_fb / V_BO) + 0.04 * (v_fb / V_BO).^8; % Small leakage + knee

% B. Snapback Transition from V_BO to Holding Point (I_H)
v_snap_0 = linspace(V_BO, V_on_base + I_H*R_on, 100);
i_snap_0 = linspace(i_fb(end), I_H, 100);

% C. Gate-Triggered Path (I_G > 0)
v_trig_path = linspace(V_trig, V_on_base + I_L*R_on, 100);
% Smooth curve bending back toward the conduction line
t = linspace(0, 1, 100);
v_ig = (1 - t).^2 * V_trig + 2*(1 - t).*t * (V_trig + 8) + t.^2 * (V_on_base + I_L*R_on);
i_ig = linspace(0.01, I_L, 100);

% D. Forward Conducting State (from I_H up to 1.2 A)
i_fc = linspace(I_H, 1.2, 200);
v_fc = V_on_base + i_fc * R_on;

% E. Reverse Blocking & Reverse Breakdown (Quadrant III)
v_rb = linspace(0, V_RBO, 200);
i_rb = 0.02 * (v_rb / abs(V_RBO)) - 0.04 * (abs(v_rb) / abs(V_RBO)).^10;

v_rbreak = linspace(V_RBO, V_RBO - 8, 100);
i_rbreak = linspace(i_rb(end), -1.1, 100);

% --- 3. Plot the Characteristics ---
figure('Color', 'w', 'Position', [100, 100, 900, 620]);
hold on; grid on; box on;

% Draw Axes through Origin (0,0)
xline(0, 'k-', 'LineWidth', 1.5);
yline(0, 'k-', 'LineWidth', 1.5);

% Plot Main Curves
p1 = plot(v_fb, i_fb, 'b-', 'LineWidth', 2.2);
plot(v_snap_0, i_snap_0, 'b--', 'LineWidth', 1.5);
p2 = plot(v_fc, i_fc, 'r-', 'LineWidth', 2.5);
p3 = plot(v_ig, i_ig, 'm--', 'LineWidth', 2.0);
p4 = plot(v_rb, i_rb, 'Color', [0 0.5 0], 'LineWidth', 2.2);
plot(v_rbreak, i_rbreak, 'Color', [0 0.5 0], 'LineWidth', 2.2);

% --- 4. Highlight Key Points & Threshold Lines ---
% Latching Current (I_L)
plot([0, V_on_base + I_L*R_on], [I_L, I_L], 'k:', 'LineWidth', 1.3);
plot(V_on_base + I_L*R_on, I_L, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 7);
text(-14, I_L, 'I_L (Latching)', 'FontWeight', 'bold', 'FontSize', 10);

% Holding Current (I_H)
plot([0, V_on_base + I_H*R_on], [I_H, I_H], 'k:', 'LineWidth', 1.3);
plot(V_on_base + I_H*R_on, I_H, 'ko', 'MarkerFaceColor', 'c', 'MarkerSize', 7);
text(-14, I_H, 'I_H (Holding)', 'FontWeight', 'bold', 'FontSize', 10);

% Breakover Voltages (V_BO and -V_BO)
plot([V_BO, V_BO], [0, i_fb(end)], 'k:', 'LineWidth', 1.3);
text(V_BO - 4, -0.08, 'V_{BO}', 'FontWeight', 'bold', 'FontSize', 11);

plot([V_RBO, V_RBO], [0, i_rb(end)], 'k:', 'LineWidth', 1.3);
text(V_RBO - 6, 0.08, '-V_{BO}', 'FontWeight', 'bold', 'FontSize', 11);

% --- 5. Region Annotations ---
text(12, 0.85, '\leftarrow Forward Conducting', 'Color', 'r', 'FontWeight', 'bold', 'FontSize', 11);
text(42, 0.08, 'Forward Blocking', 'Color', 'b', 'FontWeight', 'bold', 'FontSize', 11);
text(V_trig + 4, 0.22, 'Gate Trigger (I_G > 0)', 'Color', 'm', 'FontWeight', 'bold', 'FontSize', 10);
text(-75, -0.15, 'Reverse Blocking', 'Color', [0 0.5 0], 'FontWeight', 'bold', 'FontSize', 11);
text(-96, -0.75, 'Reverse Breakdown \rightarrow', 'Color', [0 0.5 0], 'FontWeight', 'bold', 'FontSize', 10);

% Labels and Formatting
xlim([-120, 120]);
ylim([-1.1, 1.25]);
xlabel('Anode-to-Cathode Voltage, V_T (Volts)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Anode Current, I_A (Amperes)', 'FontSize', 12, 'FontWeight', 'bold');
title('Static I-V Characteristics of a Silicon Controlled Rectifier (SCR)', 'FontSize', 14, 'FontWeight', 'bold');

legend([p1, p2, p3, p4], ...
       {'Forward Blocking (I_G = 0)', 'Forward Conducting (ON)', ...
        'Gate-Triggered Path (I_G > 0)', 'Reverse Blocking & Breakdown'}, ...
       'Location', 'northwest', 'FontSize', 10);
hold off;