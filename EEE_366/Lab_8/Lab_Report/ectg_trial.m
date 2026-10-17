load('ECGsample_250Hz.mat')

t = ECGsample(:,1);
ecg = ECGsample(:,2);

fs = 250;

% Estimate the smooth ECG
ecg_smooth = lowpass(ecg,40,fs);

% Estimated noise
noise = ecg - ecg_smooth;

figure

subplot(3,1,1)
plot(t,ecg)
xlabel('Time (s)')
ylabel('Amplitude')
title('Original ECG Signal')
grid on

subplot(3,1,2)
plot(t,ecg_smooth)
xlabel('Time (s)')
ylabel('Amplitude')
title('Estimated Clean ECG Signal')
grid on

subplot(3,1,3)
plot(t,noise)
xlabel('Time (s)')
ylabel('Amplitude')
title('Estimated Noise Component')
grid on