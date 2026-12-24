t = 0:0.001:1;                                          % Create continuous time vector from 0 to 1 sec
x_in = sin(2*pi*3*t) + 0.4*sin(2*pi*40*t);              % Analog input: 3 Hz desired signal + 40 Hz high-freq noise
x_bandlim = sin(2*pi*3*t);                              % Output of Analog Filter (40 Hz noise removed)

Ts = 0.05;                                              % Define sampling period (20 Hz sampling rate)
n = 0:Ts:1;                                             % Create discrete sampling instants
x_adc = sin(2*pi*3*n);                                  % ADC output: sampled digital values
y_dsp = 1.5 * x_adc;                                    % DS Processor: amplify digital signal by 1.5x

y_dac = interp1(n, y_dsp, t, 'previous', 'extrap');     % DAC output: zero-order hold staircase signal
y_out = 1.5 * sin(2*pi*3*t);                            % Reconstruction filter output: smoothed analog wave

figure;                                                 % Open new figure window
subplot(4,1,1);                                         % Select 1st subplot
plot(t, x_in, 'Color', [0.7 0.7 0.7]); hold on;         % Plot noisy analog input in gray
plot(t, x_bandlim, 'b', 'LineWidth', 1.5);              % Overlay band-limited signal in blue
title('1. Analog Input (gray) -> Analog Filter -> Band-Limited (blue)'); grid on;

subplot(4,1,2);                                         % Select 2nd subplot
stem(n, x_adc, 'k', 'filled');                          % Plot discrete ADC samples as stems
title('2. ADC Output (Digital Signal x[n])'); grid on;

subplot(4,1,3);                                         % Select 3rd subplot
stem(n, y_dsp, 'm', 'filled');                          % Plot processed digital samples in magenta
title('3. DS Processor Output (Processed Digital Signal y[n] = 1.5 x[n])'); grid on;

subplot(4,1,4);                                         % Select 4th subplot
stairs(n, y_dsp, 'r--', 'LineWidth', 1.2); hold on;     % Plot stepped DAC output in dashed red
plot(t, y_out, 'g', 'LineWidth', 1.5);                  % Overlay smooth reconstructed output in green
title('4. DAC Output (red dashed) -> Reconstruction Filter -> Analog Output (green)'); grid on;