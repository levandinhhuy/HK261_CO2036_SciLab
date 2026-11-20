// Clear old scripts
clc;
close;
clear;

// Compute and plot the DTFT amplitude and phase spectra of a sequence.
function plotDTFTSpectrum(x, n, w, fig_num)
    // Evaluate X(w) = sum x[n] * exp(-j*w*n) for all frequencies in w.
    X = x * exp(-%i * n' * w);            
    amplitude_spectrum = abs(X);
    phase_spectrum = atan(imag(X), real(X));

    // Create a new figure and clear any previous contents.
    scf(fig_num); clf();

    // Plot the amplitude spectrum.
    subplot(2, 1, 1);
    plot(w, amplitude_spectrum);
    xlabel('ω (rad/sample)'); ylabel('Amplitude');
    title('Amplitude Spectrum');

    // Plot the phase spectrum.
    subplot(2, 1, 2);
    plot(w, phase_spectrum);
    xlabel('ω (rad/sample)'); ylabel('Phase (rad)');
    title('Phase Spectrum');
endfunction

// Use 1001 frequency samples over one period, from -pi to pi.
w = linspace(-%pi, %pi, 1001);

// (a) x1[n] = 0.1^n u(n), approximated with samples n = 0,...,50.
n  = 0:50;
x1 = 0.1 .^ n;
plotDTFTSpectrum(x1, n, w, 0);

// (b) x2[n] = delta(n) + delta(n-1) + delta(n-2) + delta(n-3).
// The four impulses are represented by four unit-valued samples.
n  = 0:3;
x2 = ones(1, 4);
plotDTFTSpectrum(x2, n, w, 1);
