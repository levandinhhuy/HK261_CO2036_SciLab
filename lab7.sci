// Clear old scripts
clc;
close;
clear;

// Ex 6: circular convolution using the DFT
function y = circ_conv_fft(x, h)
    y = real(ifft(fft(x) .* fft(h)));
endfunction

// Ex 6: circular convolution computed directly
function y = circ_conv_direct(x, h)
    N = length(x);
    y = zeros(1, N);
    for n = 0:N-1
        for k = 0:N-1
            y(n+1) = y(n+1) + x(k+1) * h(modulo(n - k + N, N) + 1);
        end
    end
endfunction

// Ex 7: linear convolution using the FFT and zero-padding
function y = linear_conv_fft(x, h)
    L = length(x) + length(h) - 1;
    X = fft([x zeros(1, L - length(x))]);
    H = fft([h zeros(1, L - length(h))]);
    y = real(ifft(X .* H));
endfunction

// ---------- Ex 1: DFT by hand (check) ----------
disp("Ex 1a:"); disp(fft([20 5]));
disp("Ex 1b:"); disp(fft([3 2 5 1]));

// ---------- Ex 2: missing odd samples (check) ----------
X = zeros(1, 9);
X(1) = 3.1;
X(3) = 2.5 + 4.6*%i;
X(5) = -1.7 + 5.2*%i;
X(7) = 9.3 + 6.3*%i;
X(9) = 5.5 - 8.0*%i;
for k = [1 3 5 7]
    X(k+1) = conj(X(10-k));       // X(k) = conj(X(N-k))
end
disp("Ex 2: X(k) ="); disp(X);
mprintf("max |imag(x(n))| = %e\n", max(abs(imag(ifft(X)))));

// ---------- Ex 3: G(k) = X((k-2) mod 5) (check) ----------
X3 = [5 6 1 2 9];
x3 = ifft(X3);
n = 0:4;
G = fft(exp(%i*4*%pi*n/5) .* x3);
disp("Ex 3: G(k) ="); disp(real(G));

// ---------- Ex 4: circular convolution (check) ----------
g = [1 2 1 -1];
h = [0 1/3 -1/3 1/3];
disp("Ex 4: y(n) ="); disp(circ_conv_direct(g, h));

// ---------- Ex 5: x(n) = sin(2*pi*2*n/N), N = 20 ----------
N = 20;
n = 0:N-1;
x = sin(2*%pi*2*n/N);
clf;
plot(n, x, "o-");
xgrid;
title("Sketch of x(n) = sin(2*pi*2*n/N), N = 20");
xlabel("n"); ylabel("x(n)");

X5 = clean(fft(x), 1e-10);
disp("Ex 5: X(k), k = 0..19:"); disp(X5);

// ---------- Ex 6: verify circular convolution property ----------
N = 10;
x = rand(1, N);
h = rand(1, N);
y_fft = circ_conv_fft(x, h);
y_direct = circ_conv_direct(x, h);
disp("Signal x:"); disp(x);
disp("Signal h:"); disp(h);
disp("Circular convolution using FFT:"); disp(y_fft);
disp("Circular convolution computed directly:"); disp(y_direct);

diff = norm(y_fft - y_direct);
if diff < 1e-10 then
    disp("The results match within the tolerance.");
else
    disp("The results are different.");
    mprintf("Difference norm = %e\n", diff);
end

// ---------- Ex 7: linear convolution via FFT vs conv ----------
tests_x = list([3 1 4 1 5], [0 -1 2], [1 2 3]);
tests_h = list([2 7], [1 -1 0], [4 5 6 7 8]);
for t = 1:3
    xt = tests_x(t); ht = tests_h(t);
    y1 = linear_conv_fft(xt, ht);
    y2 = conv(xt, ht);
    mprintf("Test case %d:\n", t);
    disp("linear_conv_fft:"); disp(y1);
    disp("conv:"); disp(y2);
    mprintf("Difference norm = %e\n", norm(y1 - y2));
end

// ---------- Ex 8: four methods ----------
x = rand(1, 126);
g = rand(1, 126);
y_ref = conv(x, g);               // length 126 + 126 - 1 = 251

pads = [120 125 130];             // methods 2, 3, 4
for i = 1:3
    p = pads(i);
    y = real(ifft(fft([x zeros(1, p)]) .* fft([g zeros(1, p)])));
    m = min(length(y), length(y_ref));
    e = norm(y(1:m) - y_ref(1:m));
    mprintf("Method %d: FFT length = %d, error vs conv = %e\n", i+1, length(y), e);
end

// Running time of methods 1, 3 and 4
function t = time_methods(N, R)
    x = rand(1, N);
    g = rand(1, N);
    p3 = N - 1;                                 // FFT length 2N-1
    p4 = 2^nextpow2(2*N - 1) - N;               // FFT length power of 2
    t = zeros(1, 3);
    for r = 1:R
        tic(); y = conv(x, g);
        t(1) = t(1) + toc();
        tic(); y = ifft(fft([x zeros(1,p3)]) .* fft([g zeros(1,p3)]));
        t(2) = t(2) + toc();
        tic(); y = ifft(fft([x zeros(1,p4)]) .* fft([g zeros(1,p4)]));
        t(3) = t(3) + toc();
    end
    t = t / R;
endfunction

t = time_methods(126, 1000);
mprintf("N = 126:  M1 = %.7f s, M3 = %.7f s, M4 = %.7f s\n", t(1), t(2), t(3));
t = time_methods(8192, 20);
mprintf("N = 8192: M1 = %.7f s, M3 = %.7f s, M4 = %.7f s\n", t(1), t(2), t(3));
