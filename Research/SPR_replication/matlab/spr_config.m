function c = spr_config()
% Optical constants from Table 1 (scalar, isotropic approximation).
c.lambda = 633; % nm
c.nPrism = 1.5151;
c.nBTO = 2.4042;
c.nAg = 0.0563 + 4.276i;
c.nBP = 3.5 + 0.01i;
c.dBP = 0.53; % nm per monolayer
c.opt = [35 50 5]; % [BTO nm, Ag nm, BP layer count]
c.testRI = [1.360 1.401];
c.theta = (45:0.002:89.998).';
c.fieldRI = 1.360; % Fig. 5 does not specify the analyte RI
c.fieldAngle = []; % empty = use TMM resonance; override in degrees
end
