// Clear old scripts
clc;
close;
clear;

// Plot the amplitude and phase spectra of a frequency-domain signal.
function plotSpectrum(X, w, fig_num, name)
    // Select the figure and clear any previous plots.
    scf(fig_num); clf();

    // Plot the amplitude spectrum |X(w)|.
    subplot(2, 1, 1);
    plot(w, abs(X));
    xlabel("ω (rad/sample)");
    ylabel("|" + name + "(ω)|");
    title("Amplitude Spectrum of " + name);
    // Make the horizontal axis cover the complete frequency range.
    a = gca(); db = a.data_bounds; db(:, 1) = [w(1); w($)]; a.data_bounds = db;

    // Plot the phase spectrum, using atan(imaginary part, real part).
    subplot(2, 1, 2);
    plot(w, atan(imag(X), real(X)));
    xlabel("ω (rad/sample)");
    ylabel("∠" + name + "(ω) (rad)");
    title("Phase Spectrum of " + name);
    a = gca(); db = a.data_bounds; db(:, 1) = [w(1); w($)]; a.data_bounds = db;
endfunction

// Sample the frequency axis over two periods.
w = linspace(-2*%pi, 2*%pi, 1001);
// Define the system response H(w) = 1 + exp(-j*w).
H = 1 + exp(-%i*w);                  
// Define the input spectrum X(w) of a first-order system.
X = 1 ./ (1 - 0.5*exp(-%i*w));       
// Compute the output spectrum Y(w) = H(w)X(w).
Y = H .* X;                          

// Plot the output spectrum.
plotSpectrum(Y, w, 0, "Y");
