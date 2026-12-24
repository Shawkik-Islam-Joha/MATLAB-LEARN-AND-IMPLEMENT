function v = spr_pair(ri,d,c)
% [theta low, theta high, Rmin low, Rmin high, FWHM low, FWHM high, S, QF, DA]
a=spr_metrics(ri(1),d,c); b=spr_metrics(ri(2),d,c);
shift=b.angle-a.angle; S=shift/diff(ri);
v=[a.angle b.angle a.rmin b.rmin a.width b.width S S/b.width shift/b.width];
end
