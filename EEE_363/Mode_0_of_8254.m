clc;
clear;
close all;

%% 8254 MODE 0
% Simple Count = 7 timing diagram

figure('Color','w','Position',[100 100 1200 650]);

%% Time locations
t = 0:1:8;

%% Clock
clk = [0 1 0 1 0 1 0 1 0];

%% OUT
% LOW while counting
% HIGH at terminal count
out = [0 0 0 0 0 0 0 1 1];

%% Counter values
counter = [7 7 6 5 4 3 2 1 0];

%% ---------------- CLK ----------------
subplot(3,1,1);

stairs(t,clk,'LineWidth',3);

ylim([-0.2 1.2]);
yticks([0 1]);
yticklabels({'LOW','HIGH'});
grid on;

ylabel('CLK');
title('8254 Mode 0: Count = 7');

%% Mark falling edges
hold on;

falling_edges = [2 4 6 8];

for i = 1:length(falling_edges)
    xline(falling_edges(i),'--');
end

%% ---------------- OUT ----------------
subplot(3,1,2);

stairs(t,out,'LineWidth',3);

ylim([-0.2 1.2]);
yticks([0 1]);
yticklabels({'LOW','HIGH'});
grid on;

ylabel('OUT');

text(2.2,0.15,'OUT remains LOW', ...
    'FontWeight','bold');

text(7.1,1.05,'Terminal count', ...
    'FontWeight','bold');

%% ---------------- COUNTER ----------------
subplot(3,1,3);

stairs(t,counter,'LineWidth',3);

ylim([-0.5 7.5]);
yticks(0:7);

grid on;

xlabel('Clock time');
ylabel('COUNT');

%% Annotate count values
for i = 1:length(t)
    text(t(i),counter(i)+0.3,num2str(counter(i)), ...
        'HorizontalAlignment','center', ...
        'FontWeight','bold');
end

%% Explain falling edge
xline(2,'--','First counting edge', ...
    'LineWidth',1.5);

xline(8,'--','Terminal count', ...
    'LineWidth',1.5);

sgtitle('MODE 0: OUT goes HIGH at Terminal Count', ...
    'FontSize',16, ...
    'FontWeight','bold');