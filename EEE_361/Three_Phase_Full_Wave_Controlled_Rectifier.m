%% THREE-PHASE HALF-WAVE CONTROLLED RECTIFIER
% R LOAD
% Input phase-to-neutral voltages
% Gate pulses
% Output voltage
% Interactive firing-angle slider
%
% alpha = 60 degrees -> firing at:
% A: 90 deg
% B: 210 deg
% C: 330 deg
%
% Gate pulse width = 8 degrees
% Three cycles are displayed

clear;
clc;
close all;

%% ============================================================
% PARAMETERS
% =============================================================

Vm = 1;                 % Peak phase voltage (normalized)
f = 50;                 % Supply frequency
Ncycle = 3;             % Number of cycles

theta_deg = linspace(0,1080,12000);
theta = deg2rad(theta_deg);

%% Initial firing angle
alpha0 = 60;            % degrees


%% ============================================================
% FIGURE
% =============================================================

fig = figure( ...
    'Name','3-Phase Half-Wave Controlled Rectifier - R Load', ...
    'NumberTitle','off', ...
    'Color','w', ...
    'Position',[100 50 1100 850]);


%% ============================================================
% SLIDER
% =============================================================

uicontrol('Style','text', ...
    'Units','normalized', ...
    'Position',[0.08 0.015 0.16 0.035], ...
    'String','Firing angle \alpha', ...
    'FontSize',11, ...
    'FontWeight','bold', ...
    'BackgroundColor','w');

slider = uicontrol('Style','slider', ...
    'Min',0, ...
    'Max',180, ...
    'Value',alpha0, ...
    'SliderStep',[1/180 10/180], ...
    'Units','normalized', ...
    'Position',[0.25 0.02 0.50 0.03], ...
    'Callback',@(src,event) updatePlot(src,fig));

alphaText = uicontrol('Style','text', ...
    'Units','normalized', ...
    'Position',[0.77 0.015 0.12 0.035], ...
    'String',sprintf('\\alpha = %d°',alpha0), ...
    'FontSize',12, ...
    'FontWeight','bold', ...
    'BackgroundColor','w');


%% ============================================================
% STORE DATA
% =============================================================

data.Vm = Vm;
data.theta = theta;
data.theta_deg = theta_deg;
data.alphaText = alphaText;

guidata(fig,data);


%% Initial plot
updatePlot(slider,fig);


%% ============================================================
% UPDATE PLOT FUNCTION
% =============================================================

function updatePlot(src,fig)

    %% Get stored data
    data = guidata(fig);

    Vm = data.Vm;
    theta = data.theta;
    theta_deg = data.theta_deg;

    %% Firing angle
    alpha = get(src,'Value');

    % Round to nearest degree for cleaner display
    alpha = round(alpha);

    set(src,'Value',alpha);

    set(data.alphaText, ...
        'String',sprintf('\\alpha = %d°',alpha));


    %% ========================================================
    % THREE PHASE INPUT VOLTAGES
    % =========================================================

    Va = Vm*sin(theta);

    Vb = Vm*sin(theta - 2*pi/3);

    Vc = Vm*sin(theta - 4*pi/3);


    %% ========================================================
    % GATE PULSES
    % =========================================================

    % Natural firing/reference points:
    %
    % Phase A -> 30 degrees
    % Phase B -> 150 degrees
    % Phase C -> 270 degrees
    %
    % Actual firing:
    %
    % A -> 30 + alpha
    % B -> 150 + alpha
    % C -> 270 + alpha

    firingA = 30 + alpha;
    firingB = 150 + alpha;
    firingC = 270 + alpha;

    % Gate pulse width
    gateWidth = 8;

    Ga = zeros(size(theta_deg));
    Gb = zeros(size(theta_deg));
    Gc = zeros(size(theta_deg));


    % Generate gate pulses for 3 cycles
    for k = 0:2

        A = firingA + 360*k;
        B = firingB + 360*k;
        C = firingC + 360*k;

        Ga(theta_deg >= A & ...
            theta_deg < A + gateWidth) = 1;

        Gb(theta_deg >= B & ...
            theta_deg < B + gateWidth) = 1;

        Gc(theta_deg >= C & ...
            theta_deg < C + gateWidth) = 1;

    end


    %% ========================================================
    % OUTPUT VOLTAGE
    % =========================================================
    %
    % For R-load:
    %
    % Once an SCR is fired, it conducts until its phase voltage
    % becomes zero.
    %
    % Therefore:
    %
    % Phase A:
    %   firing at 30+alpha
    %   conduction until 180 degrees
    %
    % Phase B:
    %   firing at 150+alpha
    %   conduction until 300 degrees
    %
    % Phase C:
    %   firing at 270+alpha
    %   conduction until 360 degrees (and then next cycle)
    %
    % If alpha > 30 degrees, gaps appear between pulses.

    Vo = zeros(size(theta_deg));


    for k = -1:3

        %% Phase A
        startA = 30 + alpha + 360*k;
        endA   = 180 + 360*k;

        idxA = theta_deg >= startA & ...
               theta_deg < endA;

        Vo(idxA) = Va(idxA);


        %% Phase B
        startB = 150 + alpha + 360*k;
        endB   = 300 + 360*k;

        idxB = theta_deg >= startB & ...
               theta_deg < endB;

        Vo(idxB) = Vb(idxB);


        %% Phase C
        startC = 270 + alpha + 360*k;

        % C phase becomes zero at 360 degrees,
        % then repeats at 720, 1080, etc.

        endC = 360 + 360*k;

        idxC = theta_deg >= startC & ...
               theta_deg < endC;

        Vo(idxC) = Vc(idxC);

    end


    %% ========================================================
    % PLOT
    % =========================================================

    clf(fig);


    %% --------------------------------------------------------
    % 1. INPUT PHASE-TO-NEUTRAL VOLTAGES
    % ---------------------------------------------------------

    ax1 = subplot(3,1,1);

    plot(theta_deg,Va,'LineWidth',1.4);
    hold on;

    plot(theta_deg,Vb,'LineWidth',1.4);

    plot(theta_deg,Vc,'LineWidth',1.4);

    grid on;

    xlim([0 1080]);
    ylim([-1.2 1.2]);

    xticks(0:90:1080);

    ylabel('V');

    title(sprintf( ...
        'Three-Phase Input Voltages    \\alpha = %d°',alpha));

    legend('V_{an}','V_{bn}','V_{cn}', ...
        'Location','northeast');

    %% --------------------------------------------------------
    % 2. GATE PULSES
    % ---------------------------------------------------------

    ax2 = subplot(3,1,2);

    % Offset the three pulses vertically
    plot(theta_deg,Ga,'LineWidth',1.5);
    hold on;

    plot(theta_deg,Gb+1.5,'LineWidth',1.5);

    plot(theta_deg,Gc+3,'LineWidth',1.5);

    grid on;

    xlim([0 1080]);
    ylim([-0.2 4.2]);

    xticks(0:90:1080);

    yticks([0 1.5 3]);
    yticklabels({'G_a','G_b','G_c'});

    ylabel('Gate');

    title('SCR Gate Pulses');


    %% --------------------------------------------------------
    % 3. OUTPUT VOLTAGE
    % ---------------------------------------------------------

    ax3 = subplot(3,1,3);

    plot(theta_deg,Vo,'k','LineWidth',1.7);

    grid on;

    xlim([0 1080]);
    ylim([-0.1 1.2]);

    xticks(0:90:1080);

    xlabel('\theta = \omega t (degrees)');

    ylabel('V_o');

    title(sprintf( ...
        'Output Voltage for R-Load    \\alpha = %d°',alpha));


    %% ========================================================
    % FIRING ANGLE MARKERS
    % =========================================================

    for k = 0:2

        A = 30 + alpha + 360*k;
        B = 150 + alpha + 360*k;
        C = 270 + alpha + 360*k;

        % Vertical firing lines
        xline(ax1,A,'--');
        xline(ax1,B,'--');
        xline(ax1,C,'--');

        xline(ax2,A,'--');
        xline(ax2,B,'--');
        xline(ax2,C,'--');

        xline(ax3,A,'--');
        xline(ax3,B,'--');
        xline(ax3,C,'--');

    end


    %% ========================================================
    % FORMATTING
    % =========================================================

    set([ax1 ax2 ax3], ...
        'FontSize',9, ...
        'LineWidth',1);

    drawnow;

end