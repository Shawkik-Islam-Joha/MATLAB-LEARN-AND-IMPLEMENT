%% ================================================================
%  EEE 366 - EXPERIMENT 03
%  TIME DOMAIN vs FFT vs CWT
%
%  Main idea:
%       Time Domain -> "What does the signal look like?"
%       FFT         -> "What frequencies exist?"
%       CWT         -> "What frequencies exist AND WHEN?"
% =================================================================

clear;
clc;
close all;


%% ================================================================
% 1. CREATE A NON-STATIONARY SIGNAL
% =================================================================

fs = 1000;              % Sampling frequency = 1000 Hz
Ts = 1/fs;              % Sampling period = 0.001 second

t = 0:Ts:2-Ts;          % 2-second time vector
                        % Total samples = 2000


% -------- PART 1: 100 Hz signal from 0 to 1 second --------

x1 = zeros(size(t));

idx1 = t < 1;           % Logical condition: t < 1 second

x1(idx1) = sin(2*pi*100*t(idx1));


% -------- PART 2: 10 Hz signal from 1 to 2 seconds --------

x2 = zeros(size(t));

idx2 = t >= 1;          % Logical condition: t >= 1 second

x2(idx2) = sin(2*pi*10*t(idx2));


% -------- Combine the two parts --------

x = x1 + x2;


% ================================================================
% ADD A SHARP TRANSIENT / GLITCH
% ================================================================

spike_time = 0.5;                   % Spike occurs at 0.5 second
spike_index = round(spike_time*fs);

x(spike_index) = x(spike_index) + 3.5;


%% ================================================================
% 2. FIGURE WINDOW
% =================================================================

figure('Name','EEE 366: Time vs FFT vs CWT', ...
       'Color','w');

sgtitle('TIME-FREQUENCY ANALYSIS OF A NON-STATIONARY SIGNAL', ...
        'FontSize',16,'FontWeight','bold');


%% ================================================================
% 3. REPRESENTATION #1 — TIME DOMAIN
% =================================================================

subplot(3,1,1);

plot(t,x,'b','LineWidth',1.2);
grid on;

title('1. TIME DOMAIN — What does the signal look like?');
xlabel('Time (s)');
ylabel('Amplitude');

xlim([0 2]);


% -------- HIGHLIGHT THE IMPORTANT EVENTS --------

hold on;

% Vertical line where frequency changes
xline(1,'k--','LineWidth',1.5);

% Vertical line where spike occurs
xline(0.5,'r--','LineWidth',1.5);


% Labels
text(0.25,3.8,'100 Hz region', ...
     'FontWeight','bold');

text(1.35,1.4,'10 Hz region', ...
     'FontWeight','bold');

text(0.52,3.0,'Spike @ 0.5 s', ...
     'Color','r','FontWeight','bold');

hold off;


%% ================================================================
% 4. REPRESENTATION #2 — FOURIER TRANSFORM / FFT
% =================================================================

N = length(x);

% Calculate FFT
X = fft(x);

% Magnitude of FFT
X_mag = abs(X)/N;


% -------- FREQUENCY AXIS --------

f = (0:N-1)*(fs/N);


% -------- USE ONLY POSITIVE FREQUENCIES --------

half = 1:floor(N/2);


subplot(3,1,2);

plot(f(half),X_mag(half),'r','LineWidth',1.5);

grid on;

title('2. FFT — What frequencies exist in the signal?');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');

xlim([0 150]);


% -------- HIGHLIGHT EXPECTED FREQUENCIES --------

hold on;

xline(10,'k--','LineWidth',1.5);
xline(100,'k--','LineWidth',1.5);

text(12,max(X_mag(half))*0.8, ...
     '10 Hz component', ...
     'FontWeight','bold');

text(102,max(X_mag(half))*0.8, ...
     '100 Hz component', ...
     'FontWeight','bold');

hold off;


%% ================================================================
% 5. REPRESENTATION #3 — CONTINUOUS WAVELET TRANSFORM
% =================================================================

% CWT calculates wavelet coefficients at different
% time-frequency locations.

[wt,f_cwt] = cwt(x,'bump',fs);


% -------- MAGNITUDE OF CWT COEFFICIENTS --------

wt_mag = abs(wt);


subplot(3,1,3);

surface(t,f_cwt,wt_mag);

shading flat;

axis tight;

set(gca,'YScale','log');

ylim([1 150]);

colorbar;

title('3. CWT SCALOGRAM — What frequency occurs WHEN?');
xlabel('Time (s)');
ylabel('Frequency (Hz)');

colormap jet;


%% ================================================================
% 6. HIGHLIGHT THE IMPORTANT CWT FEATURES
% =================================================================

hold on;

% Frequency change at t = 1 s
xline(1,'w--','LineWidth',1.5);

% Spike at t = 0.5 s
xline(0.5,'w--','LineWidth',1.5);

% Expected frequency locations
yline(10,'w--','LineWidth',1.2);
yline(100,'w--','LineWidth',1.2);

hold off;


%% ================================================================
% 7. DISPLAY IMPORTANT INFORMATION IN COMMAND WINDOW
% =================================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('          EEE 366 - CWT EXPERIMENT\n');
fprintf('====================================================\n');

fprintf('Sampling frequency : %d Hz\n',fs);
fprintf('Sampling period    : %.4f seconds\n',Ts);
fprintf('Number of samples  : %d\n',N);
fprintf('Signal duration    : %.2f seconds\n',length(x)/fs);

fprintf('\nSignal components:\n');
fprintf('0 - 1 second       : 100 Hz\n');
fprintf('1 - 2 seconds      : 10 Hz\n');
fprintf('Transient spike    : t = 0.5 second\n');

fprintf('\nInterpretation:\n');
fprintf('FFT -> shows WHAT frequencies are present.\n');
fprintf('CWT -> shows WHAT frequencies are present AND WHEN.\n');
fprintf('====================================================\n');