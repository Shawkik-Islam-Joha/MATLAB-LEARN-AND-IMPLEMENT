%% ================================================================
%  EEE-368 Electronic Communication Sessional
%  EXPERIMENT 03: SINGLE SIDEBAND (SSB) TRANSMISSION & RECEPTION
%
%  Purpose:
%  1. Visualize message and carrier
%  2. Generate DSB-SC signal
%  3. Visualize DSB spectrum
%  4. Select LSB using filtering
%  5. Visualize SSB spectrum
%  6. Compare AM/DSB/SSB bandwidth
%  7. Demonstrate coherent/product demodulation
%  8. Compare original and recovered message
%
%  Experiment values:
%       Message frequency  = 3 kHz
%       Carrier frequency  = 452 kHz
%
% ================================================================

clear;
close all;
clc;

%% ================================================================
% 1. PARAMETERS
% ================================================================

fm = 3e3;              % Message frequency = 3 kHz
fc = 452e3;            % Carrier frequency = 452 kHz

Am = 1;                % Message amplitude
Ac = 1;                % Carrier amplitude

Fs = 5e6;              % Sampling frequency = 5 MHz
T  = 5e-3;             % Simulation duration = 5 ms

t = 0:1/Fs:T-1/Fs;

fprintf('============================================\n');
fprintf('       SSB TRANSMISSION & RECEPTION\n');
fprintf('============================================\n');

fprintf('Message frequency  = %.1f kHz\n', fm/1e3);
fprintf('Carrier frequency  = %.1f kHz\n', fc/1e3);
fprintf('LSB frequency      = %.1f kHz\n', (fc-fm)/1e3);
fprintf('USB frequency      = %.1f kHz\n', (fc+fm)/1e3);
fprintf('DSB bandwidth      = %.1f kHz\n', 2*fm/1e3);
fprintf('SSB bandwidth      = %.1f kHz\n', fm/1e3);

%% ================================================================
% 2. MESSAGE SIGNAL
% ================================================================

m = Am*cos(2*pi*fm*t);

figure('Name','1. Message Signal','NumberTitle','off');

plot(t*1e3,m,'LineWidth',1.5);
grid on;

xlabel('Time (ms)');
ylabel('Amplitude');
title('Message Signal - 3 kHz');

xlim([0 2]);

%% ================================================================
% 3. CARRIER SIGNAL
% ================================================================

c = Ac*cos(2*pi*fc*t);

figure('Name','2. Carrier Signal','NumberTitle','off');

plot(t(1:2000)*1e6,c(1:2000),'LineWidth',1.2);
grid on;

xlabel('Time (\mus)');
ylabel('Amplitude');
title('Carrier Signal - 452 kHz');

%% ================================================================
% 4. DSB-SC GENERATION
%
% DSB-SC:
%
%       s_DSB(t) = m(t) * c(t)
%
% ================================================================

dsb = m .* c;

figure('Name','3. DSB-SC Signal','NumberTitle','off');

plot(t(1:10000)*1e6,dsb(1:10000),'LineWidth',1);
grid on;

xlabel('Time (\mus)');
ylabel('Amplitude');
title('DSB-SC Signal at Modulator Output');

%% ================================================================
% 5. DSB WAVEFORM WITH MESSAGE ENVELOPE
% ================================================================

figure('Name','4. DSB with Message Envelope','NumberTitle','off');

plot(t(1:10000)*1e6,dsb(1:10000),'b');
hold on;

plot(t(1:10000)*1e6,m(1:10000),'r--','LineWidth',1.5);
plot(t(1:10000)*1e6,-m(1:10000),'r--','LineWidth',1.5);

grid on;

xlabel('Time (\mus)');
ylabel('Amplitude');
title('DSB-SC Waveform and Message Envelope');

legend('DSB-SC','+Message','-Message');

%% ================================================================
% 6. FREQUENCY SPECTRUM OF DSB
% ================================================================

N = length(t);

f = (-N/2:N/2-1)*(Fs/N);

DSB_F = fftshift(abs(fft(dsb))/N);

figure('Name','5. DSB Spectrum','NumberTitle','off');

plot(f/1e3,DSB_F,'LineWidth',1.2);
grid on;

xlabel('Frequency (kHz)');
ylabel('Magnitude');
title('Frequency Spectrum of DSB-SC');

xlim([430 475]);

hold on;

xline((fc-fm)/1e3,'--');
xline(fc/1e3,'--');
xline((fc+fm)/1e3,'--');

text((fc-fm)/1e3,0.4*max(DSB_F),...
    ' LSB = 449 kHz');

text(fc/1e3,0.7*max(DSB_F),...
    ' Carrier = 452 kHz');

text((fc+fm)/1e3,0.4*max(DSB_F),...
    ' USB = 455 kHz');

%% ================================================================
% 7. IDEAL LSB FILTER
%
% Keep:
%
%       fc - fm = 449 kHz
%
% Remove:
%
%       fc + fm = 455 kHz
%
% ================================================================

% Frequency-domain filter
LSB_filter = zeros(size(f));

% Keep positive and negative frequency components
LSB_filter( abs(abs(f)- (fc-fm)) < 2e3 ) = 1;

% Apply filter
DSB_F_complex = fftshift(fft(dsb));

SSB_F_complex = DSB_F_complex .* LSB_filter;

% Convert back to time domain
ssb_lsb = real(ifft(ifftshift(SSB_F_complex)));

%% ================================================================
% 8. PLOT LSB FILTER RESPONSE
% ================================================================

figure('Name','6. LSB Filter','NumberTitle','off');

plot(f/1e3,LSB_filter,'LineWidth',1.5);

grid on;

xlabel('Frequency (kHz)');
ylabel('Filter Gain');
title('Ideal LSB Filter');

xlim([430 475]);

%% ================================================================
% 9. SSB-LSB TIME DOMAIN SIGNAL
% ================================================================

figure('Name','7. SSB-LSB Signal','NumberTitle','off');

plot(t(1:10000)*1e6,ssb_lsb(1:10000),'LineWidth',1);

grid on;

xlabel('Time (\mus)');
ylabel('Amplitude');

title('Single Sideband - LSB Signal');

%% ================================================================
% 10. SSB SPECTRUM
% ================================================================

SSB_F = fftshift(abs(fft(ssb_lsb))/N);

figure('Name','8. SSB Spectrum','NumberTitle','off');

plot(f/1e3,SSB_F,'LineWidth',1.5);

grid on;

xlabel('Frequency (kHz)');
ylabel('Magnitude');

title('SSB-LSB Frequency Spectrum');

xlim([430 475]);

hold on;

xline((fc-fm)/1e3,'--');

text((fc-fm)/1e3,...
    0.7*max(SSB_F),...
    ' LSB = 449 kHz');

%% ================================================================
% 11. COMPARE DSB AND SSB SPECTRA
% ================================================================

figure('Name','9. DSB vs SSB Spectrum','NumberTitle','off');

plot(f/1e3,DSB_F,'LineWidth',1.2);
hold on;

plot(f/1e3,SSB_F,'LineWidth',1.5);

grid on;

xlabel('Frequency (kHz)');
ylabel('Magnitude');

title('Comparison: DSB-SC vs SSB-LSB');

legend('DSB-SC','SSB-LSB');

xlim([440 465]);

xline((fc-fm)/1e3,'--');
xline((fc+fm)/1e3,'--');

%% ================================================================
% 12. BANDWIDTH COMPARISON
% ================================================================

BW_AM  = 2*fm;
BW_SSB = fm;

figure('Name','10. Bandwidth Comparison','NumberTitle','off');

bar([BW_AM BW_SSB]/1e3);

grid on;

xticklabels({'Conventional AM / DSB','SSB'});

ylabel('Bandwidth (kHz)');
title('Bandwidth Comparison');

text(1,BW_AM/1e3,...
    sprintf(' %.1f kHz',BW_AM/1e3),...
    'VerticalAlignment','bottom');

text(2,BW_SSB/1e3,...
    sprintf(' %.1f kHz',BW_SSB/1e3),...
    'VerticalAlignment','bottom');

%% ================================================================
% 13. PRODUCT DEMODULATION
%
% For LSB:
%
%       s(t) contains a frequency at fc - fm
%
% Multiplying by:
%
%       cos(2*pi*fc*t)
%
% shifts the signal toward baseband.
%
% ================================================================

local_carrier = cos(2*pi*fc*t);

product_output = ssb_lsb .* local_carrier;

%% ================================================================
% 14. LOW-PASS FILTER FOR MESSAGE RECOVERY
% ================================================================

% Design low-pass filter
% Pass message frequency = 3 kHz
% Reject high-frequency components around 900 kHz

lp_cutoff = 10e3;

[b,a] = butter(6,lp_cutoff/(Fs/2));

recovered = filtfilt(b,a,product_output);

%% ================================================================
% 15. NORMALIZE RECOVERED MESSAGE
% ================================================================

recovered = recovered / max(abs(recovered));

%% ================================================================
% 16. PRODUCT DEMODULATION OUTPUT
% ================================================================

figure('Name','11. Product Detector Output','NumberTitle','off');

plot(t(1:10000)*1e6,...
     product_output(1:10000),'LineWidth',1);

grid on;

xlabel('Time (\mus)');
ylabel('Amplitude');

title('Product Detector Output Before LPF');

%% ================================================================
% 17. RECOVERED MESSAGE
% ================================================================

figure('Name','12. Recovered Message','NumberTitle','off');

plot(t*1e3,recovered,'LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Normalized Amplitude');

title('Recovered Message after Product Demodulation');

xlim([0 2]);

%% ================================================================
% 18. ORIGINAL VS RECOVERED MESSAGE
% ================================================================

figure('Name','13. Original vs Recovered Message',...
       'NumberTitle','off');

plot(t*1e3,m,'LineWidth',1.5);
hold on;

plot(t*1e3,recovered,'--','LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Original Message vs Recovered Message');

legend('Original Message','Recovered Message');

xlim([0 2]);

%% ================================================================
% 19. SPECTRUM OF RECOVERED MESSAGE
% ================================================================

REC_F = fftshift(abs(fft(recovered))/N);

figure('Name','14. Recovered Message Spectrum',...
       'NumberTitle','off');

plot(f/1e3,REC_F,'LineWidth',1.5);

grid on;

xlabel('Frequency (kHz)');
ylabel('Magnitude');

title('Frequency Spectrum of Recovered Message');

xlim([-30 30]);

%% ================================================================
% 20. COMPLETE SYSTEM VISUALIZATION
% ================================================================

figure('Name','15. Complete SSB System',...
       'NumberTitle','off');

subplot(4,1,1);

plot(t(1:10000)*1e6,m(1:10000),'LineWidth',1.2);
grid on;
title('1. Message Signal');
ylabel('Amplitude');

subplot(4,1,2);

plot(t(1:10000)*1e6,dsb(1:10000),'LineWidth',1);
grid on;
title('2. DSB-SC Signal');
ylabel('Amplitude');

subplot(4,1,3);

plot(t(1:10000)*1e6,ssb_lsb(1:10000),'LineWidth',1);
grid on;
title('3. SSB-LSB Signal');
ylabel('Amplitude');

subplot(4,1,4);

plot(t(1:10000)*1e6,...
     recovered(1:10000),'LineWidth',1.2);
grid on;
title('4. Recovered Message');
xlabel('Time (\mus)');
ylabel('Amplitude');

sgtitle('Complete SSB Transmission and Reception');

%% ================================================================
% 21. DISPLAY IMPORTANT RESULTS
% ================================================================

fprintf('\n============================================\n');
fprintf('             IMPORTANT RESULTS\n');
fprintf('============================================\n');

fprintf('Message frequency       = %.2f kHz\n',fm/1e3);
fprintf('Carrier frequency       = %.2f kHz\n',fc/1e3);
fprintf('Lower sideband          = %.2f kHz\n',(fc-fm)/1e3);
fprintf('Upper sideband          = %.2f kHz\n',(fc+fm)/1e3);

fprintf('\nDSB bandwidth            = %.2f kHz\n',BW_AM/1e3);
fprintf('SSB bandwidth            = %.2f kHz\n',BW_SSB/1e3);

fprintf('\nBandwidth saving with SSB = %.1f %%\n',...
        (1-BW_SSB/BW_AM)*100);

fprintf('============================================\n');