// ============================================================
// Lab 6 - Additional exercises (Problems 4.1-4.5, 4.9, 4.11)
// Tham so chuan hoa cho cac tin hieu co tham so: A = 1, a = 1, tau = 1
// ============================================================
clear; clc;
try
    cd(get_absolute_file_path("additional_lab6.sce"));   // luu hinh canh file .sce
catch

end

// ---------- Ham dung chung ----------
function stem(x, y)
    plot2d3(x', y', style=2);
    plot(x, y, "bo");
    ax = gca();
    ymin = min([0, min(y)]); ymax = max([0, max(y)]);
    pad = 0.1*(ymax - ymin) + 0.05;
    ax.data_bounds = [min(x)-0.5, ymin-pad; max(x)+0.5, ymax+pad];
endfunction


function X = dtft(x, n, w)
    X = x * exp(-%i * n' * w);
endfunction

// Ve pho bien do va pho pha cua X(w) tren [-pi, pi]
function plotspec(w, X, fname, win)
    scf(win); clf();
    ph = atan(imag(X), real(X));
    ph(abs(X) < 1e-8) = 0;          // bo pha tai cac diem bien do bang 0
    subplot(2,1,1);
    plot(w, abs(X), "b");
    xtitle("Amplitude Spectrum", "ω (rad/sample)", "Amplitude");
    subplot(2,1,2);
    plot(w, ph, "b");
    xtitle("Phase Spectrum", "ω (rad/sample)", "Phase (rad)");
    xs2png(gcf(), fname);
endfunction

// ============================================================
// Problem 4.1 - x_a(t) = A|sin(pi t / tau)|, Tp = tau
// c_k = 2A / (pi (1 - 4k^2))
// ============================================================
A = 1; tau = 1;
k = -5:5;
ck = 2*A ./ (%pi*(1 - 4*k.^2));
mag41 = abs(ck);
ph41  = %pi*sign(k);                 // c0 > 0 -> 0; ck < 0 -> +pi (k>0), -pi (k<0)
psd41 = abs(ck).^2;

scf(1); clf();
subplot(2,1,1); stem(k, mag41);
xtitle("Amplitude Spectrum", "k  (F = k/tau)", "|c_k|");
subplot(2,1,2); stem(k, ph41);
xtitle("Phase Spectrum", "k  (F = k/tau)", "Phase (rad)");
xs2png(gcf(), "fig_P41_spec.png");

scf(2); clf();
stem(k, psd41);
xtitle("Power Density Spectrum", "k  (F = k/tau)", "|c_k|^2");
xs2png(gcf(), "fig_P41_psd.png");

// Kiem tra Parseval: tong |c_k|^2 voi k lon phai tien ve A^2/2
kk = -20000:20000;
mprintf("4.1: sum|c_k|^2 = %.6f, A^2/2 = %.6f\n", sum((2*A ./ (%pi*(1 - 4*kk.^2))).^2), A^2/2);

// ============================================================
// Problem 4.2 - A = 1, a = 1
// ============================================================
A = 1; a = 1;
F = linspace(-2, 2, 1001);

Xa = A ./ (a + %i*2*%pi*F);               // (a) A e^{-at} u(t)
scf(3); clf();
subplot(2,1,1); plot(F, abs(Xa), "b");
xtitle("Amplitude Spectrum", "F (Hz)", "|X_a(F)|");
subplot(2,1,2); plot(F, atan(imag(Xa), real(Xa)), "b");
xtitle("Phase Spectrum", "F (Hz)", "Phase (rad)");
xs2png(gcf(), "fig_P42a.png");

Xb = 2*a*A ./ (a^2 + (2*%pi*F).^2);        // (b) A e^{-a|t|}, pho thuc duong
scf(4); clf();
subplot(2,1,1); plot(F, abs(Xb), "b");
xtitle("Amplitude Spectrum", "F (Hz)", "|X_a(F)|");
subplot(2,1,2); plot(F, zeros(F), "b");
xtitle("Phase Spectrum", "F (Hz)", "Phase (rad)");
ax = gca(); ax.data_bounds = [-2, -%pi/2; 2, %pi/2];
xs2png(gcf(), "fig_P42b.png");

// ============================================================
// Problem 4.3 - xung tam giac, tau = 1
// X_a(F) = tau * [sin(pi F tau) / (pi F tau)]^2   (sinc cua Scilab: sin(x)/x)
// ============================================================
tau = 1;
F = linspace(-4/tau, 4/tau, 1001);
X43 = tau * sinc(%pi*F*tau).^2;

scf(5); clf();
subplot(2,1,1); plot(F, abs(X43), "b");
xtitle("Amplitude Spectrum", "F (Hz)", "|X_a(F)|");
subplot(2,1,2); plot(F, zeros(F), "b");
xtitle("Phase Spectrum", "F (Hz)", "Phase (rad)");
ax = gca(); ax.data_bounds = [-4, -%pi/2; 4, %pi/2];
xs2png(gcf(), "fig_P43a.png");

// (c) c_k = (1/Tp) X_a(k/Tp), minh hoa voi Tp = 4 tau
Tp = 4*tau;
k = -12:12;
ck43 = (tau/Tp) * sinc(%pi*k*tau/Tp).^2;
F = linspace(-3, 3, 1001);
scf(6); clf();
plot(F, (tau/Tp)*sinc(%pi*F*tau).^2, "r--");
stem(k/Tp, ck43);
xtitle("c_k (stem) va X_a(F)/T_p (net dut), T_p = 4 tau", "F (Hz)", "c_k");
xs2png(gcf(), "fig_P43c.png");

// ============================================================
// Problem 4.4 - x(n) tuan hoan N = 6: {3, 2, 1, 0, 1, 2}
// ============================================================
N = 6;
xp = [3 2 1 0 1 2];
n0 = 0:N-1;
ck44 = clean((1/N) * xp * exp(-%i*2*%pi*n0'*n0/N));   // c_k, k = 0..5
mprintf("4.4: c_k (k = 0..5) =\n"); disp(ck44);

n = -8:8;
scf(7); clf();
stem(n, xp(pmodulo(n, N) + 1));
xtitle("Signal x(n)", "n", "x(n)");
xs2png(gcf(), "fig_P44x.png");

K = -6:11;
idx = pmodulo(K, N) + 1;
mag44 = abs(ck44);
ph44 = atan(imag(ck44), real(ck44));
scf(8); clf();
subplot(2,1,1); stem(K, mag44(idx));
xtitle("Amplitude Spectrum", "k  (w_k = 2 pi k / 6)", "|c_k|");
subplot(2,1,2); stem(K, ph44(idx));
xtitle("Phase Spectrum", "k  (w_k = 2 pi k / 6)", "Phase (rad)");
ax = gca(); ax.data_bounds = [-6.5, -%pi; 11.5, %pi];
xs2png(gcf(), "fig_P44spec.png");

mprintf("4.4: P (time) = %.6f, P (freq) = %.6f, 19/6 = %.6f\n", ..
        mean(xp.^2), sum(abs(ck44).^2), 19/6);

// ============================================================
// Problem 4.5 - x(n) = 2 + 2cos(pi n/4) + cos(pi n/2) + 0.5cos(3 pi n/4), N = 8
// ============================================================
N = 8;
n0 = 0:N-1;
x45 = 2 + 2*cos(%pi*n0/4) + cos(%pi*n0/2) + 0.5*cos(3*%pi*n0/4);
ck45 = clean((1/N) * x45 * exp(-%i*2*%pi*n0'*n0/N));
psd45 = abs(ck45).^2;
mprintf("4.5: c_k (k = 0..7) =\n"); disp(ck45);

K = -8:8;
scf(9); clf();
stem(K, psd45(pmodulo(K, N) + 1));
xtitle("Power Density Spectrum", "k  (w_k = 2 pi k / 8)", "|c_k|^2");
xs2png(gcf(), "fig_P45psd.png");

mprintf("4.5: P (time) = %.6f, P (freq) = %.6f, 53/8 = %.6f\n", ..
        mean(x45.^2), sum(psd45), 53/8);

// ============================================================
// Problem 4.9 - DTFT tinh truc tiep tren luoi w gom 1001 diem
// ============================================================
w = linspace(-%pi, %pi, 1001);

// (a) x(n) = u(n) - u(n-6)
n = 0:5; x = ones(n);
plotspec(w, dtft(x, n, w), "fig_P49a.png", 10);

// (f) x(n) = 2 - n/2, |n| <= 4
n = -4:4; x = 2 - n/2;
Xf = dtft(x, n, w);
plotspec(w, Xf, "fig_P49f.png", 11);
mprintf("4.9f: X(0) = %.4f (ly thuyet: 18)\n", real(dtft(x, n, 0)));

// (g) x(n) = {-2, -1, 0, 1, 2}
n = -2:2; x = [-2 -1 0 1 2];
plotspec(w, dtft(x, n, w), "fig_P49g.png", 12);

// ============================================================
// Problem 4.11 - x(n) = {1, 0, -1, 2, 3}, n = -3..1
// y(n) = x_e(n+2) - j x_o(n)
// ============================================================
n = -3:1; x = [1 0 -1 2 3];
nn = -3:3; xx = [x 0 0];          // x(n) tren -3..3
xr = xx($:-1:1);                  // x(-n) (khoang doi xung nen chi can dao mang)
xe = (xx + xr)/2;
xo = (xx - xr)/2;

ny = -5:3;
y = zeros(ny);
y(1:7) = y(1:7) + xe;             // x_e(n+2) nam tren n = -5..1
y(3:9) = y(3:9) - %i*xo;          // -j x_o(n) nam tren n = -3..3
mprintf("4.11: y(n), n = -5..3 =\n"); disp(y);

// Kiem tra bang DTFT: Y(w) = X_I(w) + X_R(w) e^{j2w}
X = dtft(x, n, w);
Y1 = imag(X) + real(X).*exp(%i*2*w);
Y2 = dtft(y, ny, w);
mprintf("4.11: max|Y_debai - Y_tu_y(n)| = %e\n", max(abs(Y1 - Y2)));

nplot = -6:4;
yplot = [0 y 0];
scf(13); clf();
subplot(2,1,1); stem(nplot, real(yplot));
xtitle("Real part of y(n)", "n", "Re{y(n)}");
subplot(2,1,2); stem(nplot, imag(yplot));
xtitle("Imaginary part of y(n)", "n", "Im{y(n)}");
xs2png(gcf(), "fig_P411.png");
