clc;
clear;
close all;

%% MODE 1 BASIC TIMING
% Count = 5

t = 0:0.01:10;

%% GATE
gate = zeros(size(t));
gate(t >= 2 & t < 3) = 1;

%% OUT
out = ones(size(t));
out(t >= 2.5 & t < 7.5) = 0;

%% Counter
counter = nan(size(t));

counter(t >= 2.5 & t < 3.5) = 5;
counter(t >= 3.5 & t < 4.5) = 4;
counter(t >= 4.5 & t < 5.5) = 3;
counter(t >= 5.5 & t < 6.5) = 2;
counter(t >= 6.5 & t < 7.5) = 1;

%% Clock
clk = square(2*pi*0.5*t);
clk = (clk+1)/2;

%% Plot
figure('Color','w');

subplot(4,1,1)
plot(t,clk,'LineWidth',2);
ylim([-0.2 1.2]);
yticks([0 1]);
grid on;
ylabel('CLK');

subplot(4,1,2)
plot(t,gate,'LineWidth',2);
ylim([-0.2 1.2]);
yticks([0 1]);
grid on;
ylabel('GATE');

text(2.05,1.05,'RISING EDGE = TRIGGER', ...
    'FontWeight','bold');

subplot(4,1,3)
plot(t,out,'LineWidth',3);
ylim([-0.2 1.2]);
yticks([0 1]);
grid on;
ylabel('OUT');

text(3,0.1,'LOW PULSE', ...
    'FontWeight','bold');

subplot(4,1,4)
plot(t,counter,'LineWidth',2);
ylim([-0.5 5.5]);
yticks(0:5);
grid on;
ylabel('COUNT');
xlabel('Time');

text(2.5,5.2,'5', ...
    'FontWeight','bold');

text(6.5,1.2,'Terminal count', ...
    'FontWeight','bold');

sgtitle('8254 Mode 1 - Programmable Monoshot', ...
    'FontSize',16, ...
    'FontWeight','bold');