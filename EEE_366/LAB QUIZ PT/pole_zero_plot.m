numerator = [1 0 -4];
denominator = [1 -1.8 0.81];

figure;
zplane(numerator,denominator);
title('Pole-Zero Plot');

[Z,P,K] = tf2zp(numerator,denominator);

disp('Poles:');
disp(P);

disp('Zeros:');
disp(Z);