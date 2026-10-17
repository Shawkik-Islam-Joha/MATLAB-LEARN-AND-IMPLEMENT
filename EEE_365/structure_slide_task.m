clc;
clear;
close all;

% Numerator coefficients
b = [2 -4 6 -7];

% Denominator coefficients
a = [2 3 -5 8];

% Number of samples
N = 20;

% Find impulse response
[h,n] = impz(b,a,N);

% Display impulse response
disp('Impulse response h[n]:');
disp(h);

% Plot impulse response
stem(n,h,'filled');
grid on;
xlabel('n');
ylabel('h[n]');
title('Impulse Response of H(z)');