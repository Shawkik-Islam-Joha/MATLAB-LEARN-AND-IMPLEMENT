clc;
clear;
close all;

%% =========================================================
%  COMMON PARAMETERS
% ==========================================================

Fs = 100000;              % Sampling frequency
t = 0:1/Fs:0.02;          % Time duration

fm = 1000;                % Message frequency = 1 kHz
fc = 10000;               % Carrier frequency = 10 kHz

Am = 1;                   % Message amplitude
Ac = 1;                   % Carrier amplitude

m = Am*cos(2*pi*fm*t);    % Message signal
c = Ac*cos(2*pi*fc*t);    % Carrier signal


%% =========================================================
%  1. AM MODULATION AND DEMODULATION
% ==========================================================

mu = 0.7;                 % Modulation index

% AM modulated signal
AM = Ac*(1 + mu*m).*cos(2*pi*fc*t);

% AM demodulation using envelope detection
AM_env = abs(hilbert(AM));

% Remove DC and normalize
AM_demod = AM_env - mean(AM_env);
AM_demod = AM_demod/max(abs(AM_demod));


figure('Name','AM Modulation and Demodulation');

subplot(4,1,1);
plot(t,m,'LineWidth',1);
grid on;
title('Message Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(4,1,2);
plot(t,c,'LineWidth',1);
grid on;
title('Carrier Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.001]);

subplot(4,1,3);
plot(t,AM,'LineWidth',1);
grid on;
title('AM Modulated Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(4,1,4);
plot(t,AM_demod,'LineWidth',1);
grid on;
title('AM Demodulated Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);


%% =========================================================
%  2. FM MODULATION AND DEMODULATION
% ==========================================================

kf = 5000;       % Frequency sensitivity

% FM modulation
FM = Ac*cos(2*pi*fc*t + 2*pi*kf*cumsum(m)/Fs);

% FM demodulation
analytic_FM = hilbert(FM);
phase_FM = unwrap(angle(analytic_FM));

% Instantaneous frequency
inst_freq = [diff(phase_FM)/(2*pi)*Fs 0];

% Remove carrier frequency
FM_demod = inst_freq - fc;

% Normalize
FM_demod = FM_demod/max(abs(FM_demod));


figure('Name','FM Modulation and Demodulation');

subplot(4,1,1);
plot(t,m,'LineWidth',1);
grid on;
title('Message Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(4,1,2);
plot(t,c,'LineWidth',1);
grid on;
title('Carrier Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.001]);

subplot(4,1,3);
plot(t,FM,'LineWidth',1);
grid on;
title('FM Modulated Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(4,1,4);
plot(t,FM_demod,'LineWidth',1);
grid on;
title('FM Demodulated Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);


%% =========================================================
%  3. PM MODULATION AND DEMODULATION
% ==========================================================

kp = pi/2;       % Phase sensitivity

% PM modulation
PM = Ac*cos(2*pi*fc*t + kp*m);

% PM demodulation
analytic_PM = hilbert(PM);
phase_PM = unwrap(angle(analytic_PM));

% Remove carrier phase
PM_demod = phase_PM - 2*pi*fc*t;

% Normalize
PM_demod = PM_demod/kp;


figure('Name','PM Modulation and Demodulation');

subplot(4,1,1);
plot(t,m,'LineWidth',1);
grid on;
title('Message Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(4,1,2);
plot(t,c,'LineWidth',1);
grid on;
title('Carrier Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.001]);

subplot(4,1,3);
plot(t,PM,'LineWidth',1);
grid on;
title('PM Modulated Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(4,1,4);
plot(t,PM_demod,'LineWidth',1);
grid on;
title('PM Demodulated Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);


%% =========================================================
%  4. SUPERHETERODYNE RECEIVER
% ==========================================================

% RF signal
RF = AM;

% Local oscillator
fLO = 20000;                 % Local oscillator = 20 kHz
LO = cos(2*pi*fLO*t);

% Mixer output
mixed = RF .* LO;

% IF frequency
fIF = abs(fLO - fc);

% Design bandpass filter around IF
bp = designfilt('bandpassiir', ...
    'FilterOrder',6, ...
    'HalfPowerFrequency1', ...
    fIF-2000, ...
    'HalfPowerFrequency2', ...
    fIF+2000, ...
    'SampleRate',Fs);

% IF signal
IF_signal = filtfilt(bp,mixed);

% Envelope detection
IF_env = abs(hilbert(IF_signal));

% Remove DC
receiver_output = IF_env - mean(IF_env);

% Normalize
receiver_output = receiver_output/max(abs(receiver_output));


figure('Name','Superheterodyne Receiver');

subplot(5,1,1);
plot(t,m,'LineWidth',1);
grid on;
title('Original Message Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(5,1,2);
plot(t,RF,'LineWidth',1);
grid on;
title('RF / AM Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(5,1,3);
plot(t,mixed,'LineWidth',1);
grid on;
title('Mixer Output');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(5,1,4);
plot(t,IF_signal,'LineWidth',1);
grid on;
title(['IF Signal = ',num2str(fIF/1000),' kHz']);
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);

subplot(5,1,5);
plot(t,receiver_output,'LineWidth',1);
grid on;
title('Recovered Message Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.005]);


%% =========================================================
%  DISPLAY PARAMETERS
% ==========================================================

fprintf('\n============================================\n');
fprintf('      MODULATION PARAMETERS\n');
fprintf('============================================\n');
fprintf('Message Frequency  = %d Hz\n',fm);
fprintf('Carrier Frequency  = %d Hz\n',fc);
fprintf('AM Modulation Index = %.2f\n',mu);
fprintf('FM Sensitivity      = %d Hz/V\n',kf);
fprintf('PM Sensitivity      = %.2f rad/V\n',kp);
fprintf('LO Frequency        = %d Hz\n',fLO);
fprintf('IF Frequency        = %d Hz\n',fIF);
fprintf('============================================\n');