%% ================================================================
%  EEE-368 Electronic Communication Sessional
%  EXPERIMENT 05
%
%  Generation, Observation and Demodulation of
%  Pulse Code Modulation (PCM) Signals
%
%  Detailed Conceptual Visualization
%
%  Process:
%  Analog -> Sampling -> Sample/Hold -> Quantization
%         -> Binary Encoding -> PCM Transmission
%         -> Decoding -> DAC -> Reconstruction LPF
%         -> Recovered Analog Signal
%
%  Also demonstrates:
%  - Quantization error
%  - PCM bit stream
%  - TDM concept
%  - Effect of number of bits
% ================================================================

clear;
close all;
clc;

%% ================================================================
% 1. PARAMETERS
% ================================================================

Am = 1;                 % Message amplitude
fm = 5;                 % Message frequency (Hz)

fs = 50;                % Sampling frequency (Hz)
Ts = 1/fs;              % Sampling period

nBits = 3;              % Number of bits/sample
L = 2^nBits;            % Number of quantization levels

Tsim = 0.6;             % Simulation time (seconds)

% High-resolution time axis
Fs_sim = 5000;          % Simulation sampling frequency
t = 0:1/Fs_sim:Tsim;

% Original analog message
m = Am*sin(2*pi*fm*t);


%% ================================================================
% 2. SAMPLING
% ================================================================

% Sampling instants
ts = 0:Ts:Tsim;

% Sampled message values
ms = Am*sin(2*pi*fm*ts);


%% ================================================================
% 3. SAMPLE AND HOLD
% ================================================================

% Zero-order hold:
% Each sample is held until the next sample arrives.

m_hold = interp1(ts, ms, t, 'previous', 'extrap');


%% ================================================================
% 4. QUANTIZATION
% ================================================================

% Quantizer range
xmin = -Am;
xmax = Am;

% Quantization step size
Delta = (xmax - xmin)/L;

% Quantization levels
qLevels = xmin + Delta/2 : Delta : xmax - Delta/2;

% Quantize each sample
qIndex = floor((ms - xmin)/Delta);

% Protect against edge cases
qIndex(qIndex < 0) = 0;
qIndex(qIndex > L-1) = L-1;

% Quantized values
mq = xmin + (qIndex + 0.5)*Delta;


%% ================================================================
% 5. BINARY ENCODING
% ================================================================

% Convert quantization index into binary code
binaryCodes = dec2bin(qIndex, nBits);

% Convert all binary rows into a single serial bit stream
bitStream = reshape(binaryCodes.', 1, []);

% Display sample information
fprintf('\n============================================================\n');
fprintf('PCM SAMPLE INFORMATION\n');
fprintf('============================================================\n');

fprintf('Message frequency       = %.2f Hz\n', fm);
fprintf('Sampling frequency      = %.2f Hz\n', fs);
fprintf('Number of bits/sample   = %d\n', nBits);
fprintf('Quantization levels     = %d\n', L);
fprintf('Quantization step       = %.4f\n', Delta);
fprintf('PCM bit rate            = %.2f bits/s\n', nBits*fs);

fprintf('\nFirst few samples:\n');
fprintf('Sample\tAmplitude\tQuantized\tBinary\n');

Ndisplay = min(10,length(ms));

for k = 1:Ndisplay
    fprintf('%d\t%+.4f\t%+.4f\t\t%s\n', ...
        k-1, ms(k), mq(k), binaryCodes(k,:));
end

fprintf('\nPCM Bit Stream:\n');
disp(bitStream);


%% ================================================================
% 6. PCM DECODING
% ================================================================

% At receiver:
% binary code -> decimal index -> quantized amplitude

decodedIndex = bin2dec(binaryCodes);

decodedSamples = xmin + ...
    (decodedIndex + 0.5)*Delta;


%% ================================================================
% 7. DAC STAIRCASE OUTPUT
% ================================================================

% Reconstruct staircase waveform from decoded samples
dac = interp1(ts, decodedSamples, t, ...
    'previous', 'extrap');


%% ================================================================
% 8. RECONSTRUCTION LOW-PASS FILTER
% ================================================================

% Simple FIR low-pass filter for conceptual reconstruction.
%
% Cutoff is chosen above the message frequency but below the
% sampling frequency/2.

fc = 10;                % Reconstruction filter cutoff

% FIR filter order
filterOrder = 100;

% Normalized cutoff frequency
Wn = fc/(Fs_sim/2);

% Low-pass FIR filter
b = fir1(filterOrder, Wn, 'low');

% Filter DAC staircase
recovered = filtfilt(b, 1, dac);


%% ================================================================
% 9. QUANTIZATION ERROR
% ================================================================

% Error at sample instants
quantError = ms - mq;


%% ================================================================
% FIGURE 1
% ORIGINAL ANALOG SIGNAL
% ================================================================

figure('Name','PCM - Original Analog Message', ...
       'Color','w');

plot(t,m,'LineWidth',2);

grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('1. Original Analog Message Signal');

xlim([0 Tsim]);


%% ================================================================
% FIGURE 2
% SAMPLING
% ================================================================

figure('Name','PCM - Sampling', ...
       'Color','w');

plot(t,m,'LineWidth',1.8);
hold on;

stem(ts,ms,'filled','LineWidth',1.2);

grid on;
xlabel('Time (s)');
ylabel('Amplitude');

title('2. Sampling of the Analog Message');

legend('Continuous analog signal', ...
       'Sampled values', ...
       'Location','best');

xlim([0 Tsim]);


%% ================================================================
% FIGURE 3
% SAMPLE AND HOLD
% ================================================================

figure('Name','PCM - Sample and Hold', ...
       'Color','w');

plot(t,m,'LineWidth',1.5);
hold on;

plot(t,m_hold,'LineWidth',2);

stem(ts,ms,'filled');

grid on;
xlabel('Time (s)');
ylabel('Amplitude');

title('3. Sample-and-Hold Operation');

legend('Original analog signal', ...
       'Sample-and-hold output', ...
       'Samples', ...
       'Location','best');

xlim([0 Tsim]);


%% ================================================================
% FIGURE 4
% QUANTIZATION LEVELS
% ================================================================

figure('Name','PCM - Quantization', ...
       'Color','w');

plot(t,m,'LineWidth',1.5);
hold on;

% Draw quantization levels
for k = 1:length(qLevels)
    yline(qLevels(k),'--','LineWidth',0.8);
end

stem(ts,mq,'filled','LineWidth',1.2);

grid on;
xlabel('Time (s)');
ylabel('Amplitude');

title(sprintf(['4. Quantization: %d Levels (%d Bits/Sample)'], ...
      L,nBits));

legend('Original analog signal', ...
       'Quantization levels', ...
       'Quantized samples', ...
       'Location','best');

xlim([0 Tsim]);


%% ================================================================
% FIGURE 5
% ORIGINAL VS QUANTIZED SAMPLES
% ================================================================

figure('Name','PCM - Quantized Samples', ...
       'Color','w');

plot(t,m,'LineWidth',1.8);
hold on;

stem(ts,mq,'filled','LineWidth',1.3);

grid on;
xlabel('Time (s)');
ylabel('Amplitude');

title('5. Original Signal vs Quantized Samples');

legend('Original analog signal', ...
       'Quantized samples', ...
       'Location','best');

xlim([0 Tsim]);


%% ================================================================
% FIGURE 6
% QUANTIZATION ERROR
% ================================================================

figure('Name','PCM - Quantization Error', ...
       'Color','w');

stem(ts,quantError,'filled','LineWidth',1.3);

grid on;
xlabel('Time (s)');
ylabel('Error');

title('6. Quantization Error');

yline(0,'--','LineWidth',1);

xlim([0 Tsim]);


%% ================================================================
% FIGURE 7
% BINARY CODE FOR EACH SAMPLE
% ================================================================

figure('Name','PCM - Binary Encoding', ...
       'Color','w');

axis off;

title(sprintf('7. Binary Encoding (%d bits/sample)',nBits), ...
      'FontSize',14);

Nshow = min(12,length(ms));

for k = 1:Nshow

    text(0.05, ...
        1-k/(Nshow+2), ...
        sprintf('Sample %2d    Amplitude = %+0.3f    Quantized = %+0.3f    Code = %s', ...
        k-1,ms(k),mq(k),binaryCodes(k,:)), ...
        'FontName','Courier', ...
        'FontSize',11);

end


%% ================================================================
% FIGURE 8
% SERIAL PCM BIT STREAM
% ================================================================

figure('Name','PCM - Bit Stream', ...
       'Color','w');

% Number of bits to display
Nbits_show = min(40,length(bitStream));

bits = bitStream(1:Nbits_show) - '0';

bitTime = Ts/nBits;

tb = (0:Nbits_show)*bitTime;

% Create NRZ waveform
wave = zeros(1,length(tb));

for k = 1:Nbits_show

    wave(k:k+1) = bits(k);

end

stairs(tb,wave,'LineWidth',2);

ylim([-0.2 1.2]);

grid on;
xlabel('Time (s)');
ylabel('Bit');

title('8. Serialized PCM Bit Stream');

yticks([0 1]);
yticklabels({'0','1'});

hold on;

% Mark bit boundaries
for k = 0:Nbits_show

    xline(k*bitTime,'--','LineWidth',0.5);

end


%% ================================================================
% FIGURE 9
% PCM TRANSMISSION CONCEPT
% ================================================================

figure('Name','PCM - Complete Transmission', ...
       'Color','w');

subplot(3,1,1);

plot(t,m,'LineWidth',1.8);
hold on;
stem(ts,ms,'filled');

grid on;
title('Analog Message + Samples');
ylabel('Amplitude');
xlim([0 Tsim]);


subplot(3,1,2);

plot(t,dac,'LineWidth',1.5);

grid on;
title('Decoded / DAC Staircase Output');
ylabel('Amplitude');
xlim([0 Tsim]);


subplot(3,1,3);

plot(t,m,'LineWidth',1.5);
hold on;

plot(t,recovered,'LineWidth',2);

grid on;
title('Original vs Reconstructed Signal');
xlabel('Time (s)');
ylabel('Amplitude');

legend('Original','Recovered');

xlim([0 Tsim]);


%% ================================================================
% FIGURE 10
% ORIGINAL VS RECOVERED SIGNAL
% ================================================================

figure('Name','PCM - Original vs Recovered', ...
       'Color','w');

plot(t,m,'LineWidth',2);
hold on;

plot(t,recovered,'--','LineWidth',2);

grid on;
xlabel('Time (s)');
ylabel('Amplitude');

title('10. PCM Demodulation: Original vs Recovered Signal');

legend('Original analog signal', ...
       'Recovered analog signal', ...
       'Location','best');

xlim([0 Tsim]);


%% ================================================================
% FIGURE 11
% TDM CONCEPT
% ================================================================

% Create three hypothetical channels
f1 = 5;
f2 = 8;
f3 = 12;

channel1 = sin(2*pi*f1*ts);
channel2 = 0.8*sin(2*pi*f2*ts + pi/4);
channel3 = 0.6*sin(2*pi*f3*ts + pi/2);

% Take first few samples
Ntdm = min(10,length(ts));

tdmValues = zeros(1,3*Ntdm);

tdmLabels = cell(1,3*Ntdm);

counter = 1;

for k = 1:Ntdm

    tdmValues(counter) = channel1(k);
    tdmLabels{counter} = sprintf('A%d',k-1);
    counter = counter + 1;

    tdmValues(counter) = channel2(k);
    tdmLabels{counter} = sprintf('B%d',k-1);
    counter = counter + 1;

    tdmValues(counter) = channel3(k);
    tdmLabels{counter} = sprintf('C%d',k-1);
    counter = counter + 1;

end

figure('Name','PCM - TDM Concept', ...
       'Color','w');

stem(1:length(tdmValues),tdmValues,'filled','LineWidth',1.2);

grid on;
xlabel('Time Slot');
ylabel('Sample Amplitude');

title('11. Time Division Multiplexing (TDM) Concept');

xticks(1:length(tdmValues));
xticklabels(tdmLabels);

xtickangle(45);


%% ================================================================
% FIGURE 12
% PCM BLOCK DIAGRAM
% ================================================================

figure('Name','PCM Block Diagram', ...
       'Color','w');

axis off;

title('12. Complete PCM Communication System', ...
      'FontSize',16);

% Coordinates of blocks
x = [0.02 0.15 0.28 0.41 0.54 0.67 0.80 0.93];
y = 0.5;

% Use cell arrays for multi-line text
names = {
    {'Analog','Message'}
    {'Anti-Aliasing','LPF'}
    {'Sample','& Hold'}
    {'Quantizer'}
    {'ADC /','Encoder'}
    {'PCM','Channel'}
    {'Decoder /','DAC'}
    {'Reconstruction','LPF'}
    };

% Draw blocks
for k = 1:length(names)

    rectangle('Position', ...
        [x(k)-0.045 y-0.08 0.09 0.16], ...
        'Curvature',0.05, ...
        'LineWidth',1.5);

    text(x(k), y, names{k}, ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','middle', ...
        'FontSize',9);

end

% Draw arrows
for k = 1:length(x)-1

    annotation('arrow', ...
        [x(k)+0.045 x(k+1)-0.045], ...
        [y y], ...
        'LineWidth',1.2);

end

% Output label
text(0.98,0.5,{'Recovered','Analog'}, ...
    'HorizontalAlignment','left', ...
    'VerticalAlignment','middle', ...
    'FontSize',10);
%% ================================================================
% FIGURE 13
% EFFECT OF NUMBER OF BITS
% ================================================================

bitsList = [2 3 4 6 8];

figure('Name','PCM - Effect of Number of Bits', ...
       'Color','w');

for p = 1:length(bitsList)

    nb = bitsList(p);
    LL = 2^nb;

    D = (xmax-xmin)/LL;

    qi = floor((ms-xmin)/D);

    qi(qi<0) = 0;
    qi(qi>LL-1) = LL-1;

    qq = xmin + (qi+0.5)*D;

    subplot(length(bitsList),1,p);

    plot(t,m,'LineWidth',1.2);
    hold on;

    stem(ts,qq,'filled');

    grid on;

    ylabel(sprintf('%d bit',nb));

    title(sprintf('%d-bit PCM (%d quantization levels)', ...
          nb,LL));

    xlim([0 Tsim]);

end

xlabel('Time (s)');


%% ================================================================
% 14. QUANTIZATION STEP AND LEVEL VISUALIZATION
% ================================================================

figure('Name','PCM - Quantization Levels', ...
       'Color','w');

stairs([xmin xmax],[xmin xmin], ...
       'LineWidth',1.5);

hold on;

for k = 1:length(qLevels)

    yline(qLevels(k),'--','LineWidth',0.8);

end

stem(1:length(qLevels),qLevels,'filled','LineWidth',1.2);

grid on;

xlabel('Quantization Level Number');
ylabel('Amplitude');

title(sprintf('%d Quantization Levels for %d-bit PCM', ...
      L,nBits));

xlim([0 L+1]);


%% ================================================================
% 15. NUMERICAL PERFORMANCE
% ================================================================

% Mean squared quantization error
MSE = mean(quantError.^2);

% Signal power
signalPower = mean(ms.^2);

% Quantization SNR
SQNR = 10*log10(signalPower/MSE);

fprintf('\n============================================================\n');
fprintf('PCM PERFORMANCE\n');
fprintf('============================================================\n');

fprintf('Quantization levels     = %d\n',L);
fprintf('Bits/sample             = %d\n',nBits);
fprintf('Sampling frequency      = %.2f Hz\n',fs);
fprintf('Bit rate                = %.2f bits/s\n',nBits*fs);
fprintf('Quantization step       = %.4f\n',Delta);
fprintf('Mean squared error      = %.6f\n',MSE);
fprintf('Approx. SQNR            = %.2f dB\n',SQNR);

fprintf('============================================================\n');


%% ================================================================
% 16. FINAL CONCEPT SUMMARY
% ================================================================

fprintf('\n\n');
fprintf('============================================================\n');
fprintf('PCM CONCEPT SUMMARY\n');
fprintf('============================================================\n');

fprintf('1. Analog message is generated.\n');
fprintf('2. Anti-aliasing LPF limits the message bandwidth.\n');
fprintf('3. Sampling converts continuous time into discrete-time samples.\n');
fprintf('4. Quantization converts continuous amplitude into discrete levels.\n');
fprintf('5. Encoding converts each level into binary bits.\n');
fprintf('6. Bits form the PCM digital stream.\n');
fprintf('7. Receiver decodes the binary information.\n');
fprintf('8. DAC produces a staircase approximation.\n');
fprintf('9. Reconstruction LPF smooths the staircase.\n');
fprintf('10. Recovered waveform approximates the original message.\n');
fprintf('============================================================\n');