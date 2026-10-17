Fs = 100000;
t = 0:1/Fs:0.02;

fm = 1000;
fc = 10000;
mu = 0.7;

m = cos(2*pi*fm*t);
RF_carrier = cos(2*pi*fc*t);
RF = (1 + mu*m).*RF_carrier;

fLO = 20000;
LO = cos(2*pi*fLO*t);

mixed = RF .* LO;

fIF = abs(fLO - fc);

bp = designfilt('bandpassiir','FilterOrder',6,'HalfPowerFrequency1',8500,'HalfPowerFrequency2',11500,'SampleRate',Fs);

IF_signal = filtfilt(bp,mixed);

IF_env = abs(hilbert(IF_signal));

receiver_output = IF_env - mean(IF_env);
receiver_output = receiver_output / max(abs(receiver_output));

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
