t = 1; f = 5; a = 10; fs = 10000; n = 0: (1/fs):t;
y = a*sawtooth(2*pi*f*n);
y_ts = timeseries(y,n);
plot(y_ts);
title("Original Signal");