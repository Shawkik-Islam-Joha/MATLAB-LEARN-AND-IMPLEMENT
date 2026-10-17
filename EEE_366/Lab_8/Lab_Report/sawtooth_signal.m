f = 124;
A = 100;
fs = 10000;
T = 1;
n = 0:1/fs:T-1/fs;
y = A*sawtooth(2*pi*f*n);
signal = timeseries(y,n);
