%% Three-Phase Full-Wave Controlled Bridge Rectifier (6-Pulse, CCM)
% Matches Slide 24-25 (ECE 442 Power Electronics)
clear; clc; close all;

% --- User Parameters ---
Vm_phase = 220 * sqrt(2);       % Peak phase-to-neutral voltage (V)
Vm_LL    = sqrt(3) * Vm_phase;  % Peak line-to-line voltage (V)
Ia       = 10;                  % Constant DC load current (A, high inductance)
alpha_deg = 30;                 % Firing delay angle in degrees (try 0, 30, 60, 90, 120)

alpha = deg2rad(alpha_deg);
wt = linspace(0, 2*pi, 3600);
wt_deg = rad2deg(wt);

% --- 3-Phase & Line-to-Line Voltages ---
v_an = Vm_phase * sin(wt);
v_bn = Vm_phase * sin(wt - 2*pi/3);
v_cn = Vm_phase * sin(wt + 2*pi/3);

v_ab = v_an - v_bn;
v_ac = v_an - v_cn;
v_bc = v_bn - v_cn;
v_ba = -v_ab;
v_ca = -v_ac;
v_cb = -v_bc;

% --- Initialize Waveforms ---
vo   = zeros(size(wt));
i_T1 = zeros(size(wt));
i_T4 = zeros(size(wt));

% Conduction starts at natural commutation point (pi/3) + alpha
for k = 1:length(wt)
    theta = mod(wt(k) - (pi/3 + alpha), 2*pi);
    
    if theta < pi/3                 % Interval 1: T1 & T6 ON -> vo = v_ab
        vo(k)   = v_ab(k);
        i_T1(k) = Ia;
    elseif theta < 2*pi/3           % Interval 2: T1 & T2 ON -> vo = v_ac
        vo(k)   = v_ac(k);
        i_T1(k) = Ia;
    elseif theta < pi               % Interval 3: T3 & T2 ON -> vo = v_bc
        vo(k)   = v_bc(k);
    elseif theta < 4*pi/3           % Interval 4: T3 & T4 ON -> vo = v_ba
        vo(k)   = v_ba(k);
        i_T4(k) = Ia;
    elseif theta < 5*pi/3           % Interval 5: T5 & T4 ON -> vo = v_ca
        vo(k)   = v_ca(k);
        i_T4(k) = Ia;
    else                            % Interval 6: T5 & T6 ON -> vo = v_cb
        vo(k)   = v_cb(k);
    end
end

ia  = i_T1 - i_T4;                          % Input line current for Phase A
Vdc = (3 * Vm_LL / pi) * cos(alpha);        % Theoretical average DC output

% --- Plotting ---
figure('Color', 'w', 'Position', [100, 60, 950, 780], ...
       'Name', sprintf('3-Phase Full-Wave Controlled Rectifier (alpha = %d deg)', alpha_deg));

% 1. Line-to-Line Envelopes
subplot(4, 1, 1);
plot(wt_deg, v_ab, 'r',  wt_deg, v_ac, 'b',  wt_deg, v_bc, 'k', ...
     wt_deg, v_ba, 'r--',wt_deg, v_ca, 'b--',wt_deg, v_cb, 'k--', 'LineWidth', 1.1);
yline(0, 'k-', 'Alpha', 0.4);
title(sprintf('Three-Phase Full-Wave Controlled Bridge (\\alpha = %d^\\circ, V_{dc} = %.1f V)', alpha_deg, Vdc), 'FontSize', 12);
ylabel('v_{L-L} (V)');
legend('v_{ab}','v_{ac}','v_{bc}','v_{ba}','v_{ca}','v_{cb}', 'Orientation', 'horizontal', 'Location', 'southoutside');
xlim([0 360]); xticks(0:60:360); grid on;

% 2. Output Voltage vo & Average Vdc
subplot(4, 1, 2);
plot(wt_deg, [v_ab; v_ac; v_bc; v_ba; v_ca; v_cb], 'Color', [0.85 0.85 0.85], 'LineWidth', 0.8); hold on;
plot(wt_deg, vo, 'Color', [0.85 0.1 0.1], 'LineWidth', 2.2);
yline(Vdc, 'b--', sprintf('V_{dc} = %.1f V', Vdc), 'LineWidth', 1.4, 'LabelHorizontalAlignment', 'left');
yline(0, 'k-', 'Alpha', 0.4);
ylabel('v_o (V)');
xlim([0 360]); ylim([-Vm_LL*1.15 Vm_LL*1.15]); xticks(0:60:360); grid on;

% 3. Thyristor Currents (T1 and T4)
subplot(4, 1, 3);
plot(wt_deg, i_T1, 'b', 'LineWidth', 2); hold on;
plot(wt_deg, -i_T4, 'm--', 'LineWidth', 1.8);
yline(0, 'k-', 'Alpha', 0.4);
ylabel('i_{T1}, -i_{T4} (A)');
legend('i_{T1} (Top Leg)', '-i_{T4} (Bottom Leg)', 'Location', 'northeast');
xlim([0 360]); ylim([-Ia*1.4 Ia*1.4]); xticks(0:60:360); grid on;

% 4. AC Source Line Current (ia = iT1 - iT4)
subplot(4, 1, 4);
plot(wt_deg, ia, 'Color', [0.05 0.55 0.25], 'LineWidth', 2.2); hold on;
plot(wt_deg, (4*Ia/pi)*sin(wt - alpha), 'k:', 'LineWidth', 1.2); % Fundamental component ia1
yline(0, 'k-', 'Alpha', 0.4);
ylabel('i_a (A)');
xlabel('\omega t (degrees)');
legend('Line Current i_a', 'Fundamental i_{a1}', 'Location', 'northeast');
xlim([0 360]); ylim([-Ia*1.4 Ia*1.4]); xticks(0:60:360); grid on;