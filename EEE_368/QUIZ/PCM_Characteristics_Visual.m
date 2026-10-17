%% ================================================================
%  EEE-368 ELECTRONIC COMMUNICATION SESSIONAL
%  EXPERIMENT 06
%
%  Study of PCM Signal Characteristics at Different Sampling
%  Frequencies
%
%  Detailed Conceptual Visualization
%
%  This simulation demonstrates:
%    1. Analog message
%    2. Sampling
%    3. Sample & Hold
%    4. Quantization
%    5. Binary encoding
%    6. PCM pulse stream
%    7. Decoding
%    8. Reconstruction LPF
%    9. Effect of fs = 1, 2, 2.5, 3 and 4 kHz
%   10. Nyquist sampling criterion
%
%  NOTE:
%  This is a conceptual MATLAB model for understanding the experiment.
%  It is NOT intended to exactly reproduce the hardware board output.
%% ================================================================

clear;
clc;
close all;

%% ================================================================
%                      USER PARAMETERS
%% ================================================================

fm = 400;                 % Message frequency in Hz
Am = 1;                   % Message amplitude

fs_list = [1000 2000 2500 3000 4000];  % Hz

L = 16;                   % Number of quantization levels
nBits = log2(L);          % Bits/sample

Tobs = 10/fm;             % Display 10 message cycles

% High-resolution time axis
Fs_sim = 200000;          % Simulation sampling rate
t = 0:1/Fs_sim:Tobs;

% Original analog message
m = Am*sin(2*pi*fm*t);

% Nyquist rate
fNyquist = 2*fm;

fprintf('\n============================================================\n');
fprintf('                 PCM EXPERIMENT 06\n');
fprintf('============================================================\n');

fprintf('Message frequency       = %.2f Hz\n',fm);
fprintf('Nyquist sampling rate   = %.2f Hz\n',fNyquist);
fprintf('Quantization levels     = %d\n',L);
fprintf('Bits/sample             = %d\n',nBits);
fprintf('Sampling frequencies    = 1, 2, 2.5, 3, 4 kHz\n');
fprintf('============================================================\n\n');


%% ================================================================
%                 FIGURE 1: COMPLETE PCM CONCEPT
%% ================================================================

figure('Name','PCM Complete Concept','Color','w',...
       'Position',[50 50 1400 850]);

% Use 2 kHz for detailed demonstration
fs_demo = 2000;

Ts_demo = 1/fs_demo;

% Sampling instants
ts = 0:Ts_demo:Tobs;

% Sample values
ms = Am*sin(2*pi*fm*ts);


%% ---- 1. ORIGINAL ANALOG SIGNAL ----

subplot(4,2,1);

plot(t*1000,m,'LineWidth',1.8);
grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('1. Original Analog Message');

xlim([0 3*Tobs*1000]);


%% ---- 2. SAMPLING ----

subplot(4,2,2);

plot(t*1000,m,'LineWidth',1.2);
hold on;

stem(ts*1000,ms,'filled','LineWidth',1.2);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title(sprintf('2. Sampling: f_s = %.1f kHz',fs_demo/1000));

legend('Analog signal','Samples');

xlim([0 3*Tobs*1000]);


%% ---- 3. SAMPLE AND HOLD ----

subplot(4,2,3);

% Zero-order hold
stairs(ts*1000,ms,'LineWidth',1.8);

hold on;
plot(t*1000,m,'--','LineWidth',1);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('3. Sample & Hold');

legend('Held samples','Original');


%% ---- 4. QUANTIZATION ----

subplot(4,2,4);

% Quantization range
Vmin = -Am;
Vmax = Am;

Delta = (Vmax-Vmin)/L;

% Quantization index
q_index = floor((ms-Vmin)/Delta);

q_index(q_index < 0) = 0;
q_index(q_index > L-1) = L-1;

% Quantized value
mq = Vmin + (q_index+0.5)*Delta;

plot(t*1000,m,'LineWidth',1.2);
hold on;

stairs(ts*1000, ...
       Vmin + (floor((ms(1:length(ts))-Vmin)/Delta)+0.5)*Delta,...
       'LineWidth',1.8);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title(sprintf('4. Quantization: %d levels',L));

legend('Original','Quantized');


%% ---- 5. ENCODING ----

subplot(4,2,5);

% Quantize only sample values
q_sample_index = floor((ms(1:length(ts))-Vmin)/Delta);

q_sample_index(q_sample_index < 0) = 0;
q_sample_index(q_sample_index > L-1) = L-1;

% Binary representation
binary_matrix = dec2bin(q_sample_index,nBits);

% Display first several samples
Nshow = min(12,length(ts));

imagesc(q_sample_index(1:Nshow));

colormap(gca,gray);

xlabel('Sample number');
ylabel('Quantized level');

title('5. Quantized Sample Levels');

colorbar;


%% ---- 6. PCM BINARY SEQUENCE ----

subplot(4,2,6);

bits = reshape(binary_matrix.',1,[])-'0';

NbitsShow = min(length(bits),60);

stairs(0:NbitsShow-1,bits(1:NbitsShow),...
       'LineWidth',1.8);

ylim([-0.3 1.3]);

grid on;

xlabel('Bit number');
ylabel('Logic level');

title('6. PCM Encoded Binary Bit Stream');


%% ---- 7. PCM PULSE TRAIN ----

subplot(4,2,7);

% Create rectangular pulse representation
pulse_width = 0.8;

bit_time = 1/(fs_demo*nBits);

tp = [];

yp = [];

for k = 1:NbitsShow

    t1 = (k-1)*bit_time;
    t2 = t1 + pulse_width*bit_time;

    tp = [tp t1 t2];
    yp = [yp bits(k) bits(k)];

end

stairs(tp*1000,yp,'LineWidth',1.5);

ylim([-0.2 1.2]);

grid on;

xlabel('Time (ms)');
ylabel('PCM level');

title('7. PCM Pulse Stream');


%% ---- 8. RECONSTRUCTED SIGNAL ----

subplot(4,2,8);

% Interpolate sampled values
m_reconstructed = interp1(ts,ms,t,'linear','extrap');

plot(t*1000,m,'LineWidth',1.6);
hold on;

plot(t*1000,m_reconstructed,'--','LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('8. Reconstructed Analog Signal');

legend('Original','Recovered');

xlim([0 3*Tobs*1000]);


sgtitle('COMPLETE PCM PROCESS — EXPERIMENT 06',...
        'FontSize',16,'FontWeight','bold');


%% ================================================================
%             FIGURE 2: SAMPLING FREQUENCY COMPARISON
%% ================================================================

figure('Name','Sampling Frequency Comparison','Color','w',...
       'Position',[30 30 1450 900]);

for k = 1:length(fs_list)

    fs = fs_list(k);

    Ts = 1/fs;

    % Sample times
    ts = 0:Ts:Tobs;

    % Samples
    xs = Am*sin(2*pi*fm*ts);

    % Quantization
    qi = floor((xs-Vmin)/Delta);

    qi(qi < 0) = 0;
    qi(qi > L-1) = L-1;

    xq = Vmin + (qi+0.5)*Delta;

    % Reconstruct using interpolation
    xr = interp1(ts,xq,t,'linear','extrap');

    subplot(length(fs_list),1,k);

    plot(t*1000,m,'LineWidth',1.2);
    hold on;

    stem(ts*1000,xs,...
         'filled','LineWidth',0.8);

    plot(t*1000,xr,'--','LineWidth',1.4);

    grid on;

    ylabel('A');

    if k == 1
        title('Effect of Sampling Frequency on PCM Reconstruction',...
              'FontSize',14);
    end

    if k == length(fs_list)
        xlabel('Time (ms)');
    end

    title(sprintf('f_s = %.1f kHz    |    T_s = %.3f ms    |    Samples/cycle = %.2f',...
        fs/1000,Ts*1000,fs/fm));

    xlim([0 3*Tobs*1000]);
end

legend('Original','Samples','Reconstructed',...
       'Location','eastoutside');


%% ================================================================
%              FIGURE 3: SAMPLES PER CYCLE
%% ================================================================

figure('Name','Samples Per Cycle','Color','w');

samples_per_cycle = fs_list/fm;

bar(fs_list/1000,samples_per_cycle);

grid on;

xlabel('Sampling Frequency (kHz)');
ylabel('Samples per Message Cycle');

title('Number of Samples per Cycle');

for k = 1:length(fs_list)

    text(fs_list(k)/1000,...
         samples_per_cycle(k)+0.2,...
         sprintf('%.1f',samples_per_cycle(k)),...
         'HorizontalAlignment','center',...
         'FontWeight','bold');

end


%% ================================================================
%             FIGURE 4: SAMPLING PERIOD
%% ================================================================

figure('Name','Sampling Period','Color','w');

Ts_all = 1./fs_list;

plot(fs_list/1000,Ts_all*1000,...
     '-o','LineWidth',2,'MarkerSize',8);

grid on;

xlabel('Sampling Frequency (kHz)');
ylabel('Sampling Period T_s (ms)');

title('Sampling Period vs Sampling Frequency');


%% ================================================================
%              FIGURE 5: NYQUIST VISUALIZATION
%% ================================================================

figure('Name','Nyquist Criterion','Color','w',...
       'Position',[100 100 1200 650]);

bar(fs_list/1000,fs_list/1000);

hold on;

yline(fNyquist/1000,'--','LineWidth',2);

grid on;

xlabel('Sampling Frequency (kHz)');
ylabel('Frequency (kHz)');

title('Nyquist Sampling Criterion');

legend('Actual Sampling Frequency',...
       sprintf('Nyquist Rate = %.2f kHz',fNyquist/1000),...
       'Location','northwest');

% Annotate
for k = 1:length(fs_list)

    if fs_list(k) < fNyquist
        txt = 'Below Nyquist';
    else
        txt = 'Meets Nyquist';
    end

    text(fs_list(k)/1000,...
         fs_list(k)/1000 + 0.12,...
         txt,...
         'HorizontalAlignment','center',...
         'FontWeight','bold');

end


%% ================================================================
%            FIGURE 6: QUANTIZATION VISUALIZATION
%% ================================================================

figure('Name','Quantization Process','Color','w',...
       'Position',[100 100 1300 700]);

fs = fs_demo;

Ts = 1/fs;

ts = 0:Ts:Tobs;

xs = Am*sin(2*pi*fm*ts);

qi = floor((xs-Vmin)/Delta);

qi(qi < 0) = 0;
qi(qi > L-1) = L-1;

xq = Vmin + (qi+0.5)*Delta;

% Plot only a few cycles
plot(t*1000,m,'LineWidth',1.8);
hold on;

stem(ts*1000,xs,'filled','LineWidth',1.2);

stairs(ts*1000,xq,'LineWidth',2);

% Quantization levels
levels = Vmin+Delta/2 : Delta : Vmax-Delta/2;

for k = 1:length(levels)

    yline(levels(k),'--','LineWidth',0.5);

end

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title(sprintf('Sampling + Quantization — f_s = %.1f kHz, %d Levels',...
      fs/1000,L));

legend('Original analog signal',...
       'Sampled values',...
       'Quantized values',...
       'Quantization levels');

xlim([0 3*Tobs*1000]);


%% ================================================================
%               FIGURE 7: QUANTIZATION ERROR
%% ================================================================

figure('Name','Quantization Error','Color','w');

% Interpolate quantized samples
xq_interp = interp1(ts,xq,t,'previous','extrap');

eq = m-xq_interp;

plot(t*1000,eq,'LineWidth',1.5);

grid on;

xlabel('Time (ms)');
ylabel('Quantization Error');

title('Quantization Error');

yline(Delta/2,'--','Maximum ideal +\Delta/2');
yline(-Delta/2,'--','Maximum ideal -\Delta/2');


%% ================================================================
%            FIGURE 8: PCM BINARY ENCODING TABLE
%% ================================================================

figure('Name','PCM Encoding Table','Color','w');

% Show all levels
level_numbers = (0:L-1).';

binary_codes = dec2bin(level_numbers,nBits);

% Create table-like display
axis off;

text(0.20,0.95,'PCM QUANTIZATION / ENCODING TABLE',...
     'FontSize',16,'FontWeight','bold');

text(0.20,0.88,'Level','FontSize',12,'FontWeight','bold');
text(0.45,0.88,'Quantized Amplitude','FontSize',12,'FontWeight','bold');
text(0.78,0.88,'Binary Code','FontSize',12,'FontWeight','bold');

for k = 1:L

    amp_level = Vmin+(k-0.5)*Delta;

    ypos = 0.88-k*(0.78/(L));

    text(0.20,ypos,sprintf('%d',k-1),'FontSize',11);

    text(0.45,ypos,sprintf('%.3f',amp_level),'FontSize',11);

    text(0.78,ypos,binary_codes(k,:),'FontSize',11,...
         'FontWeight','bold');

end


%% ================================================================
%             NUMERICAL RESULT SUMMARY
%% ================================================================

fprintf('\n');
fprintf('================ EXPERIMENTAL SIMULATION SUMMARY ================\n');
fprintf('Message frequency = %.2f Hz\n',fm);
fprintf('Nyquist rate      = %.2f kHz\n',fNyquist/1000);
fprintf('Quantizer levels  = %d\n',L);
fprintf('Bits/sample       = %d\n\n',nBits);

fprintf('%10s %15s %20s\n',...
       'fs(kHz)','Ts(ms)','Samples/Cycle');

fprintf('------------------------------------------------------------\n');

for k = 1:length(fs_list)

    fs = fs_list(k);

    fprintf('%10.2f %15.4f %20.2f\n',...
            fs/1000,...
            1000/fs,...
            fs/fm);

end

fprintf('============================================================\n');


%% ================================================================
%          ANIMATED VISUALIZATION OF SAMPLING
%% ================================================================

disp(' ');
disp('Press ENTER in the Command Window to start animation...');
pause;

figure('Name','Animated PCM Sampling','Color','w',...
       'Position',[100 100 1250 700]);

fs_animation = 2000;

Ts = 1/fs_animation;

sample_times = 0:Ts:Tobs;

sample_values = Am*sin(2*pi*fm*sample_times);

for k = 1:length(sample_times)

    clf;

    % Show original signal
    plot(t*1000,m,'LineWidth',1.8);

    hold on;

    % Samples collected so far
    stem(sample_times(1:k)*1000,...
         sample_values(1:k),...
         'filled','LineWidth',1.5);

    % Current sample
    plot(sample_times(k)*1000,...
         sample_values(k),...
         'o','MarkerSize',10,...
         'LineWidth',2);

    grid on;

    xlabel('Time (ms)');
    ylabel('Amplitude');

    title(sprintf(...
        'SAMPLING IN ACTION — f_s = %.1f kHz | Sample %d of %d',...
        fs_animation/1000,k,length(sample_times)),...
        'FontSize',15);

    legend('Continuous Analog Signal',...
           'Samples',...
           'Current Sample',...
           'Location','southwest');

    xlim([0 3*Tobs*1000]);

    ylim([-1.3 1.3]);

    drawnow;

    pause(0.08);

end


%% ================================================================
%                  FINAL MESSAGE
%% ================================================================

disp(' ');
disp('============================================================');
disp(' PCM EXPERIMENT 06 VISUALIZATION COMPLETE');
disp('============================================================');
disp('Key concept:');
disp('Higher sampling frequency -> more samples -> generally');
disp('better representation/reconstruction of the analog signal.');
disp(' ');
disp('Remember the Nyquist criterion: fs >= 2fm');
disp('============================================================');