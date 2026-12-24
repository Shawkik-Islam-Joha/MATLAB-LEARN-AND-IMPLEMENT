% Time-Domain Waveforms: Phase vs Line-to-Line Voltages (ABC Sequence)
wt = linspace(0, 360, 1000); % Angle in degrees
Vm = 1; % Normalized phase peak voltage

% Phase Voltages
van = Vm * sind(wt);
vbn = Vm * sind(wt - 120);
vcn = Vm * sind(wt + 120);

% Line-to-Line Voltages
vab = van - vbn; % sqrt(3)*Vm*sind(wt + 30)
vbc = vbn - vcn; % sqrt(3)*Vm*sind(wt - 90)
vca = vcn - van; % sqrt(3)*Vm*sind(wt + 150)

figure; hold on; grid on;

% Plot Phase Voltages (Solid lines)
plot(wt, van, 'b-',  'LineWidth', 1.8, 'DisplayName', 'v_{an}');
plot(wt, vbn, 'g-',  'LineWidth', 1.8, 'DisplayName', 'v_{bn}');
plot(wt, vcn, 'm-',  'LineWidth', 1.8, 'DisplayName', 'v_{cn}');

% Plot Line Voltages (Dashed lines, taller by sqrt(3))
plot(wt, vab, 'b--', 'LineWidth', 2.0, 'DisplayName', 'v_{ab}');
plot(wt, vbc, 'g--', 'LineWidth', 2.0, 'DisplayName', 'v_{bc}');
plot(wt, vca, 'm--', 'LineWidth', 2.0, 'DisplayName', 'v_{ca}');

xticks(0:30:360);
xlim([0 360]); ylim([-2 2]);
xlabel('\omega t (degrees)');
ylabel('Normalized Voltage (V / V_m)');
title('Three-Phase Phase & Line Voltage Waveforms (ABC Sequence)');
legend('Location', 'northeastoutside');