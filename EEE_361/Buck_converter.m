%% Buck Converter (CCM) Complete Waveforms Visualization
clear; clc; close all;

% --- Circuit Parameters (From Slide 43, Problem 3) ---
Vd = 12.5;          % Input DC voltage (V)
Vo_avg = 5.0;       % Average output DC voltage (V)
fs = 25e3;          % Switching frequency (Hz)
Ts = 1/fs;          % Switching period (s)
D = Vo_avg / Vd;    % Duty cycle (0.4)
R = 5;              % Load resistance (Ohms) -> Io = 1 A
L = 150e-6;         % Inductance (H)
C = 25e-6;          % Capacitance (F)

% --- Steady-State Calculations ---
Io = Vo_avg / R;                        % Average load/inductor current (A)
diL = (Vd - Vo_avg) * D * Ts / L;       % Peak-to-peak inductor current ripple (A)
I_min = Io - diL/2;                     % Minimum inductor current (A)
I_max = Io + diL/2;                     % Maximum inductor current (A)

% --- Time Vector (2.5 Switching Cycles) ---
num_cycles = 2.5;
N = 2500;
t = linspace(0, num_cycles * Ts, N);
t_us = t * 1e6;                         % Time in microseconds for plotting
tau = mod(t, Ts);                       % Position within current cycle
on_state = tau < (D * Ts);              % Logical mask: 1 when ON, 0 when OFF

% --- Waveform Generation ---
Vd_wave = Vd * ones(size(t));
Vg_wave = double(on_state);

% Inductor Current (iL)
iL = zeros(size(t));
iL(on_state)  = I_min + ((Vd - Vo_avg)/L) * tau(on_state);
iL(~on_state) = I_max - (Vo_avg/L) * (tau(~on_state) - D*Ts);

% Switch Current (IS) & Diode Current (ID)
IS = iL .* on_state;
ID = iL .* (~on_state);                 % Ramps DOWN during OFF (Red correction)

% Switch Voltage (VS) & Diode Voltage (VD)
VS = Vd * (~on_state);
VD = -Vd * on_state;

% Load Current (Io), Capacitor Current (IC), and Output Voltage (Vo)
Io_wave = Io * ones(size(t));
IC = iL - Io;                           % Pure AC component of inductor current (iLac)
vC_ripple = cumtrapz(t, IC) / C;        % Integral of IC/C gives parabolic voltage ripple
Vo_wave = Vo_avg + vC_ripple - mean(vC_ripple);

% --- Plotting ---
figure('Name', 'Buck Converter CCM Waveforms', 'Color', 'w', 'Position', [100, 50, 750, 950]);

signals = {Vd_wave, Vg_wave, iL, IS, ID, VS, VD, Io_wave, IC, Vo_wave};
titles  = {'V_d (Input Voltage)', 'V_g (Gate Control)', 'i_L (Inductor Current)', ...
           'I_S (Switch Current)', 'I_D (Diode Current - Corrected)', ...
           'V_S (Switch Voltage)', 'V_D (Diode Voltage)', 'I_o (Load Current)', ...
           'I_C (Capacitor Current = i_{Lac})', 'V_o (Output Voltage Ripple)'};
ylabels = {'V', 'Logic', 'A', 'A', 'A', 'V', 'V', 'A', 'A', 'V'};
colors  = {'k', 'b', [0 0.45 0.74], [0.47 0.67 0.19], 'r', ...
           [0.85 0.33 0.1], [0.49 0.18 0.56], 'k', [0 0.5 0.5], [0.64 0.08 0.18]};

for k = 1:10
    subplot(10, 1, k);
    plot(t_us, signals{k}, 'LineWidth', 1.5, 'Color', colors{k});
    hold on;
    yline(0, 'k:', 'LineWidth', 0.8);
    
    % Add vertical dashed lines at switching transitions
    for c = 0:floor(num_cycles)
        xline(c*Ts*1e6, '--', 'Color', [0.7 0.7 0.7]);
        if (c + D) <= num_cycles
            xline((c + D)*Ts*1e6, '--', 'Color', [0.7 0.7 0.7]);
        end
    end
    
    % Add average dashed line for iL and Vo
    if k == 3, yline(Io, 'k--', 'LineWidth', 1); end
    if k == 10, yline(Vo_avg, 'k--', 'LineWidth', 1); end
    
    ylabel(ylabels{k}, 'FontWeight', 'bold');
    title(titles{k}, 'FontSize', 9, 'Units', 'normalized', 'Position', [0.01, 0.72, 0], 'HorizontalAlignment', 'left');
    grid on;
    xlim([0, num_cycles * Ts * 1e6]);
    
    % Adjust y-limits for clean breathing room
    ymin = min(signals{k}); ymax = max(signals{k});
    if ymin == ymax
        ylim([ymin - 2, ymax + 2]);
    else
        pad = 0.2 * (ymax - ymin);
        ylim([ymin - pad, ymax + pad]);
    end
    
    if k < 10
        set(gca, 'XTickLabel', []);
    else
        xlabel('Time (\mus)', 'FontWeight', 'bold');
    end
end