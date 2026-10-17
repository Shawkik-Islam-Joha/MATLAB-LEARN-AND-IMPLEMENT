%% ================================================================
%  EEE-368 ELECTRONIC COMMUNICATION SESSIONAL
%
%  EXPERIMENT 02:
%  Analysis of AM Signal Demodulation Using an Envelope Detector
%
%  This MATLAB simulation demonstrates:
%       1. AM generation
%       2. Envelope formation
%       3. Diode rectification
%       4. RC envelope detection
%       5. Message recovery
%       6. Under / 100% / Over modulation
%       7. Modulation index calculation
%       8. Effect of diode forward voltage
%       9. Frequency spectrum
%
% ================================================================

clear;
close all;
clc;

%% ================================================================
%                    1. SYSTEM PARAMETERS
% ================================================================

% Message signal frequency
fm = 1e3;              % 1 kHz

% Carrier frequency
fc = 20e3;             % 20 kHz

% Sampling frequency
fs = 2e6;              % 2 MHz

% Simulation duration
T = 5e-3;              % 5 ms

% Time vector
t = 0:1/fs:T-1/fs;

% Carrier amplitude
Ac = 1;

% Message amplitude
Am = 1;

% Modulation indices
mu_under = 0.44;
mu_100   = 1.00;
mu_over  = 1.89;

% Diode forward voltage
Vd = 0.0;              % Ideal diode initially

% RC detector parameters
R = 10e3;              % 10 kOhm
C = 10e-9;             % 10 nF

% Time constant
tau = R*C;

fprintf('====================================================\n');
fprintf('        AM ENVELOPE DETECTOR SIMULATION\n');
fprintf('====================================================\n\n');

fprintf('Message frequency     = %.2f kHz\n', fm/1e3);
fprintf('Carrier frequency     = %.2f kHz\n', fc/1e3);
fprintf('Sampling frequency    = %.2f MHz\n', fs/1e6);
fprintf('RC time constant      = %.3e s\n', tau);
fprintf('RC time constant      = %.2f us\n\n', tau*1e6);

%% ================================================================
%                    2. MESSAGE SIGNAL
% ================================================================

m = Am*cos(2*pi*fm*t);

figure('Name','Message Signal','Color','w');

plot(t*1e3,m,'LineWidth',1.5);
grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Original Message Signal');

xlim([0 3]);

%% ================================================================
%                    3. CARRIER SIGNAL
% ================================================================

c = Ac*cos(2*pi*fc*t);

figure('Name','Carrier Signal','Color','w');

plot(t*1e3,c,'LineWidth',1);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('High-Frequency Carrier Signal');

xlim([0 1]);

%% ================================================================
%              4. FUNCTION FOR AM GENERATION
% ================================================================

% AM equation:
%
% s(t) = Ac [1 + mu*cos(2*pi*fm*t)] cos(2*pi*fc*t)

am_signal = @(mu) ...
    Ac*(1 + mu*cos(2*pi*fm*t)).*cos(2*pi*fc*t);

%% ================================================================
%              5. THREE AM SIGNALS
% ================================================================

AM_under = am_signal(mu_under);
AM_100   = am_signal(mu_100);
AM_over  = am_signal(mu_over);

%% ================================================================
%              6. PLOT ALL THREE AM WAVEFORMS
% ================================================================

figure('Name','Three AM Modulation Conditions','Color','w');

subplot(3,1,1)

plot(t*1e3,AM_under,'LineWidth',1);
hold on;

env_under = Ac*(1 + mu_under*cos(2*pi*fm*t));

plot(t*1e3,env_under,'--','LineWidth',1.5);
plot(t*1e3,-env_under,'--','LineWidth',1.5);

grid on;
xlabel('Time (ms)');
ylabel('Amplitude');

title('Under-Modulated AM: \mu = 0.44');

xlim([0 3]);


subplot(3,1,2)

plot(t*1e3,AM_100,'LineWidth',1);
hold on;

env_100 = Ac*(1 + mu_100*cos(2*pi*fm*t));

plot(t*1e3,env_100,'--','LineWidth',1.5);
plot(t*1e3,-env_100,'--','LineWidth',1.5);

grid on;
xlabel('Time (ms)');
ylabel('Amplitude');

title('100% Modulated AM: \mu = 1');


subplot(3,1,3)

plot(t*1e3,AM_over,'LineWidth',1);
hold on;

env_over = Ac*(1 + mu_over*cos(2*pi*fm*t));

plot(t*1e3,env_over,'--','LineWidth',1.5);
plot(t*1e3,-env_over,'--','LineWidth',1.5);

grid on;
xlabel('Time (ms)');
ylabel('Amplitude');

title('Over-Modulated AM: \mu = 1.89');

xlim([0 3]);

sgtitle('Comparison of AM Modulation Conditions');

%% ================================================================
%              7. CALCULATE Vmax AND Vmin
% ================================================================

fprintf('\n====================================================\n');
fprintf('             MODULATION INDEX CALCULATION\n');
fprintf('====================================================\n');

% Theoretical envelope maximum and minimum
%
% Vmax = Ac(1 + mu)
% Vmin = Ac(1 - mu)

Vmax_under = Ac*(1 + mu_under);
Vmin_under = Ac*(1 - mu_under);

Vmax_100 = Ac*(1 + mu_100);
Vmin_100 = Ac*(1 - mu_100);

Vmax_over = Ac*(1 + mu_over);
Vmin_over = Ac*(1 - mu_over);

% Oscilloscope formula:
%
% mu = (Vmax - Vmin)/(Vmax + Vmin)

mu_calc_under = ...
    (Vmax_under - Vmin_under) / ...
    (Vmax_under + Vmin_under);

mu_calc_100 = ...
    (Vmax_100 - Vmin_100) / ...
    (Vmax_100 + Vmin_100);

mu_calc_over = ...
    (Vmax_over - Vmin_over) / ...
    (Vmax_over + Vmin_over);

fprintf('\nUNDER-MODULATION\n');
fprintf('Vmax = %.3f V\n',Vmax_under);
fprintf('Vmin = %.3f V\n',Vmin_under);
fprintf('mu   = %.3f\n',mu_calc_under);

fprintf('\n100%% MODULATION\n');
fprintf('Vmax = %.3f V\n',Vmax_100);
fprintf('Vmin = %.3f V\n',Vmin_100);
fprintf('mu   = %.3f\n',mu_calc_100);

fprintf('\nOVER-MODULATION\n');
fprintf('Vmax = %.3f V\n',Vmax_over);
fprintf('Vmin = %.3f V\n',Vmin_over);
fprintf('mu   = %.3f\n',mu_calc_over);

%% ================================================================
%          8. DIODE RECTIFICATION
% ================================================================

% Ideal half-wave rectifier:
%
% diode output = max(AM signal,0)

rect_under = max(AM_under - Vd,0);
rect_100   = max(AM_100   - Vd,0);
rect_over  = max(AM_over  - Vd,0);

%% ================================================================
%          9. VISUALIZE DIODE RECTIFICATION
% ================================================================

figure('Name','Diode Rectification','Color','w');

subplot(2,1,1)

plot(t*1e3,AM_100,'LineWidth',1);
hold on;

plot(t*1e3,rect_100,'LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('AM Signal and Diode Rectified Signal');

legend('AM signal','After diode');

xlim([0 1]);


subplot(2,1,2)

plot(t*1e3,rect_100,'LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Positive Half-Wave After Diode');

xlim([0 1]);

%% ================================================================
%          10. RC ENVELOPE DETECTOR FUNCTION
% ================================================================

% The capacitor:
%
%   charges quickly when input > capacitor voltage
%
%   discharges through R when input decreases
%
% This is a discrete-time model of the diode + RC envelope detector.

function y = envelope_detector(x,fs,R,C)

    dt = 1/fs;

    tau = R*C;

    % Exponential discharge factor
    alpha = exp(-dt/tau);

    y = zeros(size(x));

    y(1) = x(1);

    for n = 2:length(x)

        if x(n) > y(n-1)

            % Fast charging
            y(n) = x(n);

        else

            % Slow discharge through resistor
            y(n) = alpha*y(n-1);

        end

    end

end

%% ================================================================
%          11. APPLY ENVELOPE DETECTOR
% ================================================================

det_under = envelope_detector(rect_under,fs,R,C);
det_100   = envelope_detector(rect_100,fs,R,C);
det_over  = envelope_detector(rect_over,fs,R,C);

%% ================================================================
%          12. REMOVE DC COMPONENT
% ================================================================

% The detector output contains:
%
%       Carrier DC level + message variation
%
% We subtract the average value to recover the AC message.

rec_under = det_under - mean(det_under);
rec_100   = det_100   - mean(det_100);
rec_over  = det_over  - mean(det_over);

%% ================================================================
%          13. PLOT COMPLETE DEMODULATION PROCESS
% ================================================================

figure('Name','Complete AM Demodulation Process','Color','w');

% ------------------------------------------------
% Message
% ------------------------------------------------

subplot(5,1,1)

plot(t*1e3,m,'LineWidth',1.5);

grid on;

ylabel('m(t)');
title('1. Original Message Signal');

xlim([0 3]);


% ------------------------------------------------
% AM signal
% ------------------------------------------------

subplot(5,1,2)

plot(t*1e3,AM_100,'LineWidth',1);

hold on;

plot(t*1e3,env_100,'--','LineWidth',1.5);

plot(t*1e3,-env_100,'--','LineWidth',1.5);

grid on;

ylabel('AM');

title('2. 100% AM Signal and Envelope');

xlim([0 3]);


% ------------------------------------------------
% Diode output
% ------------------------------------------------

subplot(5,1,3)

plot(t*1e3,rect_100,'LineWidth',1);

grid on;

ylabel('Rectified');

title('3. After Diode Rectification');

xlim([0 3]);


% ------------------------------------------------
% RC output
% ------------------------------------------------

subplot(5,1,4)

plot(t*1e3,det_100,'LineWidth',1.5);

hold on;

plot(t*1e3,env_100,'--','LineWidth',1.5);

grid on;

ylabel('Detector');

title('4. RC Envelope Detector Output');

legend('Detector output','Ideal envelope');

xlim([0 3]);


% ------------------------------------------------
% Recovered message
% ------------------------------------------------

subplot(5,1,5)

plot(t*1e3,m,'LineWidth',1.5);

hold on;

plot(t*1e3,rec_100,'--','LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Message');

title('5. Original vs Recovered Message');

legend('Original','Recovered');

xlim([0 3]);

sgtitle('AM Demodulation Using an Envelope Detector');

%% ================================================================
%          14. COMPARISON: ALL THREE DEMODULATION CASES
% ================================================================

figure('Name','Recovered Signals for Three Modulation Conditions',...
       'Color','w');

subplot(3,1,1)

plot(t*1e3,m,'LineWidth',1.5);
hold on;
plot(t*1e3,rec_under,'--','LineWidth',1.2);

grid on;

title('Under-Modulation: \mu = 0.44');

ylabel('Amplitude');

legend('Original message','Recovered');

xlim([0 3]);


subplot(3,1,2)

plot(t*1e3,m,'LineWidth',1.5);
hold on;
plot(t*1e3,rec_100,'--','LineWidth',1.2);

grid on;

title('100% Modulation: \mu = 1');

ylabel('Amplitude');

legend('Original message','Recovered');

xlim([0 3]);


subplot(3,1,3)

plot(t*1e3,m,'LineWidth',1.5);
hold on;
plot(t*1e3,rec_over,'--','LineWidth',1.2);

grid on;

title('Over-Modulation: \mu = 1.89');

xlabel('Time (ms)');
ylabel('Amplitude');

legend('Original message','Recovered');

xlim([0 3]);

sgtitle('Effect of Modulation Index on Demodulation');

%% ================================================================
%          15. ENVELOPE COMPARISON
% ================================================================

figure('Name','Envelope Comparison','Color','w');

subplot(3,1,1)

plot(t*1e3,env_under,'LineWidth',1.5);

grid on;

title('Under-Modulated Envelope (\mu = 0.44)');

ylabel('Envelope');

xlim([0 3]);


subplot(3,1,2)

plot(t*1e3,env_100,'LineWidth',1.5);

grid on;

title('100% Modulated Envelope (\mu = 1)');

ylabel('Envelope');

xlim([0 3]);


subplot(3,1,3)

plot(t*1e3,env_over,'LineWidth',1.5);

grid on;

title('Over-Modulated Envelope (\mu = 1.89)');

xlabel('Time (ms)');
ylabel('Envelope');

xlim([0 3]);

sgtitle('AM Envelope for Different Modulation Indices');

%% ================================================================
%          16. FREQUENCY SPECTRUM OF AM SIGNAL
% ================================================================

% FFT of 100% AM signal

N = length(AM_100);

Y = fft(AM_100);

P2 = abs(Y/N);

P1 = P2(1:floor(N/2)+1);

P1(2:end-1) = 2*P1(2:end-1);

f = fs*(0:floor(N/2))/N;

figure('Name','AM Frequency Spectrum','Color','w');

plot(f/1e3,P1,'LineWidth',1.2);

grid on;

xlabel('Frequency (kHz)');
ylabel('Magnitude');

title('Frequency Spectrum of 100% AM Signal');

xlim([0 30]);

%% ================================================================
%          17. MARK IMPORTANT AM FREQUENCIES
% ================================================================

figure('Name','AM Spectrum with Components','Color','w');

plot(f/1e3,P1,'LineWidth',1.2);

hold on;

xline(fm/1e3,'--','Message frequency');
xline(fc/1e3,'--','Carrier frequency');
xline((fc-fm)/1e3,'--','Lower sideband');
xline((fc+fm)/1e3,'--','Upper sideband');

grid on;

xlabel('Frequency (kHz)');
ylabel('Magnitude');

title('AM Spectrum: Carrier and Sidebands');

xlim([0 30]);

%% ================================================================
%          18. EFFECT OF DIODE FORWARD VOLTAGE
% ================================================================

% Now introduce a practical diode forward voltage.

Vd_practical = 0.2;

rect_practical = max(AM_100 - Vd_practical,0);

det_practical = envelope_detector( ...
    rect_practical,fs,R,C);

rec_practical = ...
    det_practical - mean(det_practical);

figure('Name','Effect of Diode Forward Voltage','Color','w');

subplot(3,1,1)

plot(t*1e3,AM_100,'LineWidth',1);

grid on;

title('AM Input');

ylabel('Amplitude');

xlim([0 2]);


subplot(3,1,2)

plot(t*1e3,det_100,'LineWidth',1.5);
hold on;

plot(t*1e3,det_practical,'--','LineWidth',1.5);

grid on;

title('Detector Output');

ylabel('Amplitude');

legend('Ideal diode','Practical diode');

xlim([0 2]);


subplot(3,1,3)

plot(t*1e3,rec_100,'LineWidth',1.5);
hold on;

plot(t*1e3,rec_practical,'--','LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Recovered');

title('Effect of Diode Forward Voltage on Recovered Signal');

legend('V_D = 0 V','V_D = 0.2 V');

xlim([0 2]);

sgtitle('Effect of Diode Forward-Voltage Drop');

%% ================================================================
%          19. CALCULATE RECOVERY ERROR
% ================================================================

% Normalize signals for comparison

m_norm = m / max(abs(m));

rec100_norm = ...
    rec_100 / max(abs(rec_100));

recunder_norm = ...
    rec_under / max(abs(rec_under));

recovery_error_100 = ...
    sqrt(mean((m_norm-rec100_norm).^2));

recovery_error_under = ...
    sqrt(mean((m_norm-recunder_norm).^2));

fprintf('\n====================================================\n');
fprintf('             RECOVERY ERROR\n');
fprintf('====================================================\n');

fprintf('100%% modulation normalized RMSE = %.5f\n',...
    recovery_error_100);

fprintf('Under modulation normalized RMSE = %.5f\n',...
    recovery_error_under);

%% ================================================================
%          20. FINAL SUMMARY
% ================================================================

fprintf('\n====================================================\n');
fprintf('                  FINAL SUMMARY\n');
fprintf('====================================================\n');

fprintf('\nAM Equation:\n');
fprintf('s(t) = Ac[1 + mu*cos(2*pi*fm*t)]cos(2*pi*fc*t)\n');

fprintf('\nModulation Index Formula:\n');
fprintf('mu = (Vmax - Vmin)/(Vmax + Vmin)\n');

fprintf('\nExperimental Cases:\n');

fprintf('Under modulation : mu = %.2f < 1\n',mu_under);
fprintf('100%% modulation  : mu = %.2f = 1\n',mu_100);
fprintf('Over modulation  : mu = %.2f > 1\n',mu_over);

fprintf('\nEnvelope detector:\n');
fprintf('Diode -> charges capacitor at positive peaks\n');
fprintf('Capacitor -> stores detected voltage\n');
fprintf('Resistor -> provides discharge path\n');

fprintf('\nConclusion:\n');
fprintf('Envelope detection works properly for mu <= 1.\n');
fprintf('Over-modulation causes envelope distortion.\n');

fprintf('\n====================================================\n');
fprintf('              SIMULATION COMPLETE\n');
fprintf('====================================================\n');