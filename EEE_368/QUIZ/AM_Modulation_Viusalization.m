%% EEE-368 Experiment 1
% Study of Amplitude Modulation (AM)
% Visualization of modulation index, envelope, sidebands and bandwidth

clear;
clc;
close all;

%% ============================================================
%  1. BASIC PARAMETERS
% =============================================================

Ac = 1;              % Carrier amplitude
fc = 100e3;          % Carrier frequency = 100 kHz

Am = 0.5;            % Message amplitude
fm = 5e3;            % Message frequency = 5 kHz

% Modulation index
mu = Am/Ac;

fprintf('Modulation Index = %.3f\n', mu);

%% ============================================================
%  2. TIME VECTOR
% =============================================================

Fs = 5e6;            % Sampling frequency
T  = 2e-3;           % Total simulation time

t = 0:1/Fs:T-1/Fs;

%% ============================================================
%  3. MESSAGE SIGNAL
% =============================================================

m = Am*cos(2*pi*fm*t);

%% ============================================================
%  4. CARRIER SIGNAL
% =============================================================

c = Ac*cos(2*pi*fc*t);

%% ============================================================
%  5. AM SIGNAL
% =============================================================

s = Ac*(1 + mu*cos(2*pi*fm*t)) .* cos(2*pi*fc*t);

%% ============================================================
%  6. AM ENVELOPE
% =============================================================

upperEnvelope = Ac*(1 + mu*cos(2*pi*fm*t));
lowerEnvelope = -upperEnvelope;

%% ============================================================
%  7. TIME-DOMAIN PLOTS
% =============================================================

figure('Name','AM Time Domain','NumberTitle','off');

% Message
subplot(3,1,1);

plot(t*1e3, m, 'LineWidth', 1.5);
grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Message Signal');

xlim([0 1]);

% Carrier
subplot(3,1,2);

plot(t*1e3, c, 'LineWidth', 1);
grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Carrier Signal');

% Show only a small portion so carrier can be seen clearly
xlim([0 0.1]);

% AM signal
subplot(3,1,3);

plot(t*1e3, s, 'LineWidth', 0.8);
hold on;

plot(t*1e3, upperEnvelope, '--', 'LineWidth', 1.5);
plot(t*1e3, lowerEnvelope, '--', 'LineWidth', 1.5);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title(sprintf('AM Signal, \\mu = %.2f', mu));

legend('AM signal','Upper envelope','Lower envelope');

xlim([0 1]);

%% ============================================================
%  8. ZOOMED AM WAVEFORM
% =============================================================

figure('Name','AM Waveform and Envelope','NumberTitle','off');

plot(t*1e3, s, 'LineWidth', 0.8);
hold on;

plot(t*1e3, upperEnvelope, '--', 'LineWidth', 2);
plot(t*1e3, lowerEnvelope, '--', 'LineWidth', 2);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('AM Waveform with Envelope');

legend('AM signal','Upper envelope','Lower envelope');

xlim([0 0.4]);

%% ============================================================
%  9. CALCULATE A AND B FROM ENVELOPE
% =============================================================

A = Ac*(1 + mu);
B = Ac*(1 - mu);

mu_from_envelope = (A-B)/(A+B);

fprintf('\nMaximum envelope A = %.3f\n', A);
fprintf('Minimum envelope B = %.3f\n', B);
fprintf('Calculated modulation index = %.3f\n', mu_from_envelope);

%% ============================================================
%  10. UNDER / PERFECT / OVER MODULATION
% =============================================================

mu_values = [0.5 1.0 1.5];

figure('Name','Under Perfect Over Modulation','NumberTitle','off');

for k = 1:length(mu_values)

    mu_test = mu_values(k);

    s_test = Ac*(1 + mu_test*cos(2*pi*fm*t)) ...
             .* cos(2*pi*fc*t);

    envelope_test = Ac*(1 + mu_test*cos(2*pi*fm*t));

    subplot(3,1,k);

    plot(t*1e3, s_test, 'LineWidth', 0.7);
    hold on;

    plot(t*1e3, envelope_test, '--', 'LineWidth', 1.5);
    plot(t*1e3, -envelope_test, '--', 'LineWidth', 1.5);

    grid on;

    xlabel('Time (ms)');
    ylabel('Amplitude');

    if mu_test < 1
        modulationType = 'Under Modulation';
    elseif mu_test == 1
        modulationType = '100% / Perfect Modulation';
    else
        modulationType = 'Over Modulation';
    end

    title(sprintf('\\mu = %.1f  →  %s', ...
        mu_test, modulationType));

    xlim([0 0.4]);

end

%% ============================================================
%  11. VISUALIZE THE EFFECT OF MESSAGE AMPLITUDE
% =============================================================

Am_values = [0.3 0.7 1.0 1.3];

figure('Name','Effect of Message Amplitude','NumberTitle','off');

for k = 1:length(Am_values)

    Am_test = Am_values(k);
    mu_test = Am_test/Ac;

    s_test = Ac*(1 + mu_test*cos(2*pi*fm*t)) ...
             .* cos(2*pi*fc*t);

    envelope_test = Ac*(1 + mu_test*cos(2*pi*fm*t));

    subplot(4,1,k);

    plot(t*1e3, s_test, 'LineWidth', 0.7);
    hold on;

    plot(t*1e3, envelope_test, '--', 'LineWidth', 1.5);
    plot(t*1e3, -envelope_test, '--', 'LineWidth', 1.5);

    grid on;

    xlabel('Time (ms)');
    ylabel('Amplitude');

    title(sprintf('Am = %.1f,  \\mu = %.1f', ...
        Am_test, mu_test));

    xlim([0 0.3]);

end

%% ============================================================
%  12. AM FREQUENCY SPECTRUM
% =============================================================

N = length(s);

S = fft(s);

% Shift zero frequency to center
S_shifted = fftshift(S);

% Frequency axis
f = (-N/2:N/2-1)*(Fs/N);

% Normalize spectrum
S_mag = abs(S_shifted)/N;

figure('Name','AM Frequency Spectrum','NumberTitle','off');

plot(f/1e3, S_mag, 'LineWidth', 1.2);

grid on;

xlabel('Frequency (kHz)');
ylabel('Magnitude');

title('Frequency Spectrum of AM Signal');

xlim([80 120]);

%% ============================================================
%  13. MARK CARRIER AND SIDEBANDS
% =============================================================

figure('Name','AM Spectrum with Carrier and Sidebands', ...
       'NumberTitle','off');

plot(f/1e3, S_mag, 'LineWidth', 1.2);
hold on;

% Important frequencies
f_LSB = fc - fm;
f_carrier = fc;
f_USB = fc + fm;

% Vertical lines
xline(f_LSB/1e3, '--', 'LSB');
xline(f_carrier/1e3, '--', 'Carrier');
xline(f_USB/1e3, '--', 'USB');

grid on;

xlabel('Frequency (kHz)');
ylabel('Magnitude');

title('AM Spectrum');

xlim([80 120]);

%% ============================================================
%  14. DISPLAY IMPORTANT AM FREQUENCIES
% =============================================================

fprintf('\n================ AM FREQUENCY INFORMATION ================\n');

fprintf('Message frequency       = %.2f kHz\n', fm/1e3);
fprintf('Carrier frequency       = %.2f kHz\n', fc/1e3);

fprintf('Lower Sideband          = %.2f kHz\n', ...
    (fc-fm)/1e3);

fprintf('Carrier                 = %.2f kHz\n', ...
    fc/1e3);

fprintf('Upper Sideband          = %.2f kHz\n', ...
    (fc+fm)/1e3);

fprintf('AM Bandwidth            = %.2f kHz\n', ...
    (2*fm)/1e3);

%% ============================================================
%  15. POWER RELATIONSHIP
% =============================================================

% Carrier power assuming 1-ohm load
Pc = Ac^2/2;

% Total AM power for conventional AM
Pt = Pc*(1 + mu^2/2);

% Sideband power
Psidebands = Pt - Pc;

fprintf('\n================ POWER INFORMATION =======================\n');

fprintf('Carrier Power           = %.4f W\n', Pc);
fprintf('Sideband Power          = %.4f W\n', Psidebands);
fprintf('Total AM Power          = %.4f W\n', Pt);

%% ============================================================
%  16. EXPERIMENTAL VALUES FROM YOUR REPORT
% =============================================================

fprintf('\n================ EXPERIMENT 1 VALUES =====================\n');

% Figure 4
A4 = 106;
B4 = 30;

mu4 = (A4-B4)/(A4+B4);

fprintf('Figure 4: A = %d mV, B = %d mV\n', A4, B4);
fprintf('Figure 4: Modulation Index = %.3f\n', mu4);

% Figure 5
A5 = 304;
B5 = 0;

mu5 = (A5-B5)/(A5+B5);

fprintf('\nFigure 5: A = %d mV, B = %d mV\n', A5, B5);
fprintf('Figure 5: Modulation Index = %.3f\n', mu5);

% Figure 6
A6 = 256;
B6 = -68;

mu6 = (A6-B6)/(A6+B6);

fprintf('\nFigure 6: A = %d mV, B = %d mV\n', A6, B6);
fprintf('Figure 6: Modulation Index = %.3f\n', mu6);

%% ============================================================
%  17. PLOT YOUR THREE EXPERIMENTAL MODULATION CASES
% =============================================================

experimental_mu = [mu4 mu5 mu6];

figure('Name','Experiment 1 Modulation Cases', ...
       'NumberTitle','off');

for k = 1:3

    mu_test = experimental_mu(k);

    s_test = Ac*(1 + mu_test*cos(2*pi*fm*t)) ...
             .* cos(2*pi*fc*t);

    envelope_test = Ac*(1 + mu_test*cos(2*pi*fm*t));

    subplot(3,1,k);

    plot(t*1e3, s_test, 'LineWidth', 0.7);
    hold on;

    plot(t*1e3, envelope_test, '--', 'LineWidth', 1.5);
    plot(t*1e3, -envelope_test, '--', 'LineWidth', 1.5);

    grid on;

    xlabel('Time (ms)');
    ylabel('Amplitude');

    if mu_test < 1
        typeText = 'Under Modulation';
    elseif mu_test == 1
        typeText = '100% Modulation';
    else
        typeText = 'Over Modulation';
    end

    title(sprintf('Experimental Case %d: \\mu = %.3f → %s', ...
        k, mu_test, typeText));

    xlim([0 0.3]);

end

%% ============================================================
%  18. FINAL SUMMARY
% =============================================================

fprintf('\n===========================================================\n');
fprintf('                 AM SUMMARY\n');
fprintf('===========================================================\n');

fprintf('AM equation:\n');
fprintf('s(t) = Ac [1 + mu cos(2*pi*fm*t)] cos(2*pi*fc*t)\n\n');

fprintf('Modulation index:\n');
fprintf('mu = Am/Ac\n');
fprintf('mu = (A-B)/(A+B)\n\n');

fprintf('Classification:\n');
fprintf('mu < 1  -> Under modulation\n');
fprintf('mu = 1  -> 100%% modulation\n');
fprintf('mu > 1  -> Over modulation\n\n');

fprintf('Frequency components:\n');
fprintf('LSB      = fc - fm\n');
fprintf('Carrier  = fc\n');
fprintf('USB      = fc + fm\n\n');

fprintf('Bandwidth = 2*fm\n');

fprintf('===========================================================\n');