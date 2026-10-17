%% ================================================================
%  EEE-368 ELECTRONIC COMMUNICATION SESSIONAL
%
%  EXPERIMENT 04
%  Generation, Observation and Demodulation of
%  PAM and PTM Signals
%
%  CONCEPTUAL MATLAB VISUALIZATION
%
%  This script demonstrates:
%    1. Message signal
%    2. Sampling pulse train
%    3. Natural-sampled PAM
%    4. PAM demodulation using LPF
%    5. Sample-and-hold operation
%    6. Staircase PTM
%    7. Ramp waveform
%    8. Staircase + ramp
%    9. Comparator output (PWM)
%   10. PPM generation
%   11. PTM demodulation
%   12. PAM vs PTM comparison
%
%  Based on the signal flow described in Experiment 04.
% ================================================================

clear;
close all;
clc;

%% ================================================================
% 1. PARAMETERS
% ================================================================

% Message signal
fm = 1000;                 % Message frequency = 1 kHz
Am = 1;                    % Message amplitude

% Sampling
fs = 16000;                % Sampling frequency = 16 kHz
Ts = 1/fs;                 % Sampling period

% Simulation
cycles = 3;                % Number of message cycles
Tsim = cycles/fm;

% Use a high simulation frequency
Fs_sim = 1e6;              % Simulation sampling frequency
dt = 1/Fs_sim;
t = 0:dt:Tsim-dt;

% Message signal
m = Am*cos(2*pi*fm*t);

fprintf('====================================================\n');
fprintf(' EXPERIMENT 04: PAM AND PTM VISUALIZATION\n');
fprintf('====================================================\n');
fprintf('Message frequency       = %.2f Hz\n',fm);
fprintf('Sampling frequency      = %.2f Hz\n',fs);
fprintf('Sampling period         = %.2f us\n',Ts*1e6);
fprintf('Sampling ratio fs/fm    = %.2f\n',fs/fm);
fprintf('====================================================\n\n');


%% ================================================================
% 2. MESSAGE SIGNAL
% ================================================================

figure('Name','Experiment 04 - Message Signal','Color','w');

plot(t*1000,m,'LineWidth',1.8);
grid on;

xlabel('Time (ms)');
ylabel('Amplitude');
title('Original Message Signal m(t)');

xlim([0 Tsim*1000]);

%% ================================================================
% 3. SAMPLING PULSE TRAIN
% ================================================================

% Pulse width for visualization
pulseWidth = 0.12*Ts;

% Generate rectangular sampling pulses
samplingPulses = zeros(size(t));

sampleTimes = 0:Ts:Tsim;

for k = 1:length(sampleTimes)

    idx = t >= sampleTimes(k) & ...
          t < sampleTimes(k)+pulseWidth;

    samplingPulses(idx) = 1;
end

figure('Name','Sampling Pulse Train','Color','w');

plot(t*1000,samplingPulses,'LineWidth',1.2);

grid on;
xlabel('Time (ms)');
ylabel('Amplitude');
title('Periodic Sampling Pulse Train');

xlim([0 Tsim*1000]);
ylim([-0.1 1.2]);


%% ================================================================
% 4. NATURAL-SAMPLED PAM
% ================================================================
%
% Natural sampling:
%
% PAM(t) = message(t) during sampling pulses
%          0 otherwise
%
% Therefore the pulse amplitude follows the
% instantaneous value of the message.

pam = m .* samplingPulses;

figure('Name','PAM Natural Sampling','Color','w');

plot(t*1000,m,'LineWidth',1.6);
hold on;

plot(t*1000,pam,'LineWidth',1.2);

grid on;
xlabel('Time (ms)');
ylabel('Amplitude');

title('PAM by Natural Sampling');

legend('Message m(t)','Natural-Sampled PAM');

xlim([0 Tsim*1000]);


%% ================================================================
% 5. ZOOMED PAM VIEW
% ================================================================

% Show only one message cycle
zoomTime = 1/fm;

figure('Name','PAM Detailed View','Color','w');

plot(t*1000,m,'LineWidth',1.5);
hold on;

plot(t*1000,pam,'LineWidth',1.2);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('PAM: Pulse Amplitudes Follow the Message');

xlim([0 zoomTime*1000]);


%% ================================================================
% 6. PAM DEMODULATION USING LOW-PASS FILTER
% ================================================================

% Design low-pass Butterworth filter
% Cutoff must be above message frequency
% and below sampling-frequency related components.

fc = 2500;                 % LPF cutoff frequency
filterOrder = 6;

[b,a] = butter(filterOrder,fc/(Fs_sim/2),'low');

% Filter PAM
pamRecovered = filtfilt(b,a,pam);

% Normalize recovered signal for easy comparison
pamRecovered = pamRecovered / max(abs(pamRecovered));

figure('Name','PAM Demodulation','Color','w');

plot(t*1000,m,'LineWidth',1.8);
hold on;

plot(t*1000,pamRecovered,'--','LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('PAM Demodulation Using Low-Pass Filter');

legend('Original Message','Recovered Message');

xlim([0 Tsim*1000]);


%% ================================================================
% 7. SAMPLE-AND-HOLD OPERATION
% ================================================================
%
% PTM section:
%
% Message -> Sampler/Hold -> Staircase waveform
%
% Every sample is held until the next sample.

sampleValues = zeros(size(sampleTimes));

for k = 1:length(sampleTimes)

    sampleValues(k) = ...
        Am*cos(2*pi*fm*sampleTimes(k));
end

% Generate staircase waveform
staircase = zeros(size(t));

for k = 1:length(sampleTimes)-1

    idx = t >= sampleTimes(k) & ...
          t < sampleTimes(k+1);

    staircase(idx) = sampleValues(k);
end

% Last interval
idx = t >= sampleTimes(end);
if any(idx)
    staircase(idx) = sampleValues(end);
end


%% ================================================================
% 8. MESSAGE VS SAMPLE-AND-HOLD
% ================================================================

figure('Name','Sample and Hold','Color','w');

plot(t*1000,m,'LineWidth',1.5);
hold on;

stairs(t*1000,staircase,'LineWidth',1.8);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Sample-and-Hold: Message to Staircase');

legend('Original Message','Sample-and-Hold Output');

xlim([0 Tsim*1000]);


%% ================================================================
% 9. STAIRCASE PTM
% ================================================================
%
% The staircase signal represents the sampled message.
%
% This corresponds to the staircase PTM waveform
% shown in the experiment report.

figure('Name','Staircase PTM','Color','w');

plot(t*1000,m,'LineWidth',1.2);
hold on;

stairs(t*1000,staircase,'LineWidth',2);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Formation of Staircase PTM Signal');

legend('Message','Staircase PTM');

xlim([0 Tsim*1000]);


%% ================================================================
% 10. GENERATE A SAWTOOTH/RAMP
% ================================================================
%
% For conceptual visualization, one ramp occurs during
% every sampling period.
%
% This makes the amplitude-to-time conversion very clear.
%
% ramp goes from -1 to +1 during every Ts.

phase = mod(t,Ts)/Ts;

ramp = -1 + 2*phase;


%% ================================================================
% 11. STAIRCASE + RAMP
% ================================================================
%
% The experiment uses an adder before the comparator.
%
% We visualize both waveforms together.

figure('Name','Staircase and Ramp','Color','w');

plot(t*1000,staircase,'LineWidth',1.8);
hold on;

plot(t*1000,ramp,'LineWidth',1.2);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Staircase PTM and Ramp Waveforms');

legend('Staircase PTM','Ramp');

xlim([0 2/fm*1000]);


%% ================================================================
% 12. COMPARATOR -> PWM
% ================================================================
%
% Comparator principle:
%
% if ramp < staircase:
%       output = 1
% else:
%       output = 0
%
% The crossing time depends on the staircase level.
%
% This converts amplitude information into time information.

pwm = double(ramp < staircase);


%% ================================================================
% 13. PWM VISUALIZATION
% ================================================================

figure('Name','PWM Generation','Color','w');

plot(t*1000,staircase,'LineWidth',1.5);
hold on;

plot(t*1000,ramp,'LineWidth',1.0);

% Scale PWM for visualization
pwmPlot = 1.3*pwm - 1.3;

plot(t*1000,pwmPlot,'LineWidth',1.2);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Comparator Output: PWM Generation');

legend('Staircase PTM','Ramp','PWM');

xlim([0 2/fm*1000]);

ylim([-1.6 1.6]);


%% ================================================================
% 14. GENERATE PPM FROM PWM
% ================================================================
%
% Conceptually, PPM can be obtained by detecting
% transitions of the PWM waveform.
%
% Here we use the rising edge of PWM.
%
% Each detected edge produces a narrow pulse.
%
% The pulse position now carries the information.

pwmRising = [0 diff(pwm)] > 0;

% Create narrow PPM pulses around rising edges
ppm = zeros(size(t));

ppmWidth = 0.06*Ts;

edgeIndices = find(pwmRising);

for k = 1:length(edgeIndices)

    edgeTime = t(edgeIndices(k));

    idx = t >= edgeTime & ...
          t < edgeTime + ppmWidth;

    ppm(idx) = 1;
end


%% ================================================================
% 15. PPM VISUALIZATION
% ================================================================

figure('Name','PPM Generation','Color','w');

plot(t*1000,ppm,'LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('PPM: Pulse Position Changes with Message');

xlim([0 2/fm*1000]);

ylim([-0.1 1.2]);


%% ================================================================
% 16. SHOW MESSAGE + PPM TOGETHER
% ================================================================

figure('Name','Message and PPM','Color','w');

plot(t*1000,m,'LineWidth',1.5);
hold on;

plot(t*1000,ppm,'LineWidth',1.1);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('Message Signal and Pulse Position Modulation');

legend('Message','PPM');

xlim([0 2/fm*1000]);


%% ================================================================
% 17. PTM DEMODULATION
% ================================================================
%
% Ideal conceptual reconstruction:
%
% The timing information is converted back into
% a waveform and then low-pass filtered.
%
% For visualization, we reconstruct a signal from
% the PPM pulse positions.
%
% The pulse position within each sampling period
% is mapped back to an amplitude.

recoveredPTM = zeros(size(t));

% Find one PPM pulse in each sampling interval
for k = 1:length(sampleTimes)-1

    tStart = sampleTimes(k);
    tEnd   = sampleTimes(k+1);

    idxInterval = t >= tStart & t < tEnd;

    if any(ppm(idxInterval))

        localIndices = find(ppm(idxInterval));

        if ~isempty(localIndices)

            % Position of pulse inside sampling period
            localTime = t(localIndices(1));

            normalizedPosition = ...
                (localTime - tStart)/Ts;

            % Convert position back to amplitude
            %
            % This is a conceptual inverse mapping.
            reconstructedValue = ...
                1 - 2*normalizedPosition;

            recoveredPTM(idxInterval) = ...
                reconstructedValue;
        end
    end
end


%% ================================================================
% 18. LOW-PASS FILTER PTM RECOVERY
% ================================================================

ptmRecoveredFiltered = filtfilt(b,a,recoveredPTM);

% Normalize
if max(abs(ptmRecoveredFiltered)) > 0
    ptmRecoveredFiltered = ...
        ptmRecoveredFiltered / max(abs(ptmRecoveredFiltered));
end


%% ================================================================
% 19. PTM DEMODULATED SIGNAL
% ================================================================

figure('Name','PTM Demodulation','Color','w');

plot(t*1000,m,'LineWidth',1.8);
hold on;

plot(t*1000,ptmRecoveredFiltered,'--','LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('PTM Demodulation and Message Reconstruction');

legend('Original Message','Recovered Message');

xlim([0 Tsim*1000]);


%% ================================================================
% 20. COMPLETE PAM SIGNAL CHAIN
% ================================================================

figure('Name','Complete PAM Chain','Color','w');

tiledlayout(4,1);

nexttile;
plot(t*1000,m,'LineWidth',1.5);
grid on;
title('1. Message Signal');
ylabel('Amplitude');
xlim([0 Tsim*1000]);

nexttile;
plot(t*1000,samplingPulses,'LineWidth',1.2);
grid on;
title('2. Sampling Pulses');
ylabel('Amplitude');
xlim([0 Tsim*1000]);

nexttile;
plot(t*1000,pam,'LineWidth',1.1);
grid on;
title('3. PAM Signal');
ylabel('Amplitude');
xlim([0 Tsim*1000]);

nexttile;
plot(t*1000,pamRecovered,'LineWidth',1.5);
grid on;
title('4. Reconstructed Message after LPF');
xlabel('Time (ms)');
ylabel('Amplitude');
xlim([0 Tsim*1000]);


%% ================================================================
% 21. COMPLETE PTM SIGNAL CHAIN
% ================================================================

figure('Name','Complete PTM Chain','Color','w');

tiledlayout(6,1);

nexttile;
plot(t*1000,m,'LineWidth',1.4);
grid on;
title('1. Original Message');
ylabel('Amplitude');
xlim([0 2/fm*1000]);

nexttile;
stairs(t*1000,staircase,'LineWidth',1.5);
grid on;
title('2. Sample-and-Hold / Staircase PTM');
ylabel('Amplitude');
xlim([0 2/fm*1000]);

nexttile;
plot(t*1000,ramp,'LineWidth',1.2);
grid on;
title('3. Ramp');
ylabel('Amplitude');
xlim([0 2/fm*1000]);

nexttile;
plot(t*1000,staircase,'LineWidth',1.4);
hold on;
plot(t*1000,ramp,'LineWidth',1.0);
grid on;
title('4. Staircase + Ramp');
ylabel('Amplitude');
legend('Staircase','Ramp');
xlim([0 2/fm*1000]);

nexttile;
plot(t*1000,pwm,'LineWidth',1.1);
grid on;
title('5. Comparator Output / PWM');
ylabel('Amplitude');
ylim([-0.2 1.2]);
xlim([0 2/fm*1000]);

nexttile;
plot(t*1000,ppm,'LineWidth',1.2);
grid on;
title('6. PPM Output');
xlabel('Time (ms)');
ylabel('Amplitude');
ylim([-0.2 1.2]);
xlim([0 2/fm*1000]);


%% ================================================================
% 22. PAM VS PTM COMPARISON
% ================================================================

figure('Name','PAM vs PTM Comparison','Color','w');

tiledlayout(3,1);

nexttile;
plot(t*1000,m,'LineWidth',1.5);
grid on;
title('Message Signal');
ylabel('Amplitude');
xlim([0 2/fm*1000]);

nexttile;
plot(t*1000,pam,'LineWidth',1.1);
grid on;
title('PAM: Information in Pulse Amplitude');
ylabel('Amplitude');
xlim([0 2/fm*1000]);

nexttile;
plot(t*1000,ppm,'LineWidth',1.2);
grid on;
title('PTM/PPM: Information in Pulse Timing');
xlabel('Time (ms)');
ylabel('Amplitude');
ylim([-0.2 1.2]);
xlim([0 2/fm*1000]);


%% ================================================================
% 23. DISPLAY IMPORTANT VALUES
% ================================================================

fprintf('\n');
fprintf('================ IMPORTANT CONCEPTS ================\n');

fprintf('\nPAM:\n');
fprintf('  Pulse amplitude  -> varies with message\n');
fprintf('  Pulse width      -> approximately constant\n');
fprintf('  Pulse position   -> approximately constant\n');

fprintf('\nPTM:\n');
fprintf('  Message -> Sample/Hold -> Staircase\n');
fprintf('  Staircase + Ramp -> Comparator\n');
fprintf('  Comparator output -> PWM\n');
fprintf('  PWM -> PPM conversion\n');
fprintf('  PTM -> Limiter -> Pre-filter -> Filter\n');

fprintf('\nDemodulation:\n');
fprintf('  PAM -> Low-pass filter -> Message\n');
fprintf('  PTM -> Limiter -> Filtering -> Message\n');

fprintf('\n=====================================================\n');
fprintf(' Simulation completed successfully.\n');
fprintf('=====================================================\n');