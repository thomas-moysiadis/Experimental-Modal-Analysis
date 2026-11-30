clear
clc
format long

load 'Experimental_Data.dat';
data = Experimental_Data;

x = data(:,1:10); % 10 Measurement Locations
f = data(:,11); % 1 Excitation Force

fs = 4096; % Sampling Frequency (Hz)
n = size(data,1); % Number of Samples
b=[0:(n-1)/2];
fr=b*fs/n;

% Fast Fourier Transform (FFT) of the measured signals and calculation
% of the Frequency Response Functions (FRFs) using Auto-Spectral Density
% (ASD) and Cross-Spectral Density (CSD) estimates
for i = 1:10
    fx = fft(x(:,i));
    ff = fft(f);

    sfx = conj(ff).*fx;
    sxf = fx.*conj(ff);
    sff = conj(ff).*ff;
    sxx = conj(fx).*fx;

    h2(:,i) = sxx./sxf;
    h1m = abs(h2(:,i));
    h1m_1 = h1m(1:n/2,1);
    h1i = imag(h2(:,i));
    h1i_1 = h1i(1:n/2,1);

    H(:,i) = h1m_1;
    HI(:,i) = h1i_1;

    np = floor(n/2);
    fig(i) = figure;
    semilogy(fr(1:np)*2*pi, H(:,i), "b"); % FRF Norm Plots
    xlabel("Frequency ω (rad/s)");
    ylabel("Magnitude");
    title("Magnitude of acceleration FRF (abs(H" + num2str(i) + "10))");
    grid on
end

[pk,loc] = findpeaks(H(1:np,7),'MinPeakProminence',10); % Peak Identification
% The 7th FRF is selected because it provides the clearest representation
% of the first five resonance peaks, allowing the identification of the
% first 5 natural frequencies and their corresponding damping ratios.
figure
plot(fr(1:np),abs(H(1:np,7)));
hold on
plot(fr(loc),pk,'ro','MarkerSize',4); % First 5 peaks of the 7th FRF
axis([0 fs/4 0 max(abs(H(:,7)))])
xlabel("Frequency (Hz)");
ylabel("Magnitude");
title("7th FRF with the first 5 resonance peaks");
grid on
hold off

natFreq = fr(loc(1:5)); % First 5 natural frequencies
disp("The first 5 natural frequencies of the beam (Hz):");
disp(natFreq);

Hmax = pk(1:5); % First 5 resonance peaks
H_hpb = Hmax/sqrt(2);

for k = 1:5
    w1(k,:) = [fr(loc(k)-floor(fs/20)) fr(loc(k)+floor(fs/20))]; 
    l1(k,:) = [H_hpb(k) H_hpb(k)];
    
    [xout,yout] = intersections(fr(1:np),abs(H((1:np),7)),w1(k,:),l1(k,:));
     damp(k,1) = (xout(2)-xout(1))/(2*natFreq(k)); % Damping ratio estimation using the Peak-Amplitude method
end
disp("The damping ratios corresponding to the first 5 natural frequencies:");
disp(damp');

Mode = zeros(4,size(H,2)+1);
for k = 1:size(H,2)
    Mode(:,k+1) = HI(loc(1:4),k); % Calculation of the first 4 mode shapes using the imaginary part of the 7th FRF
end

L = 650; % Beam Length (mm)
Beam_Length = 0:L/10:L; % Accelerometer locations along the beam
nodalLine = zeros(1,size(Beam_Length,2)); % Undeformed Beam

figure(12)
plot(Beam_Length, Mode, '-s', Beam_Length, nodalLine, 'k--', 'LineWidth', 1.4); % First 4 mode shapes
legend('Mode 1', 'Mode 2', 'Mode 3', 'Mode 4', 'Location','best');
xlabel('Beam Length (mm)');
title('The first 4 Mode Shapes');
grid on

[frf, freq] = modalfrf(f, x(:,7), fs, rectwin(np), 0.5*np); % Calculation of the 7th FRF, which provides the clearest resonance peaks
figure(13);
semilogy(fr(1:np), H(:,7), "b");
hold on
semilogy(freq, abs(frf).*(2*pi*freq).^2, "r"); % Comparison between the FRF estimated using modalfrf and the FRF calculated using ASD and CSD
xlabel("Frequency (Hz)");
ylabel("Magnitude");
axis([0 fs/3 0 max(abs(H(:,7)))])
legend(["FRF with ASD/CSD", "FRF with modalfrf"]);
title('Comparison of the 7th acceleration FRF estimated using ASD/CSD and modalfrf');
grid on
hold off

figure(14)
modalsd(frf, freq, fs, 'MaxModes', 20, 'SCriteria', [1e-4 0.002], 'FitMethod', 'lsrf'); % Stabilization Diagram based on the 7th FRF

[fn, dmp, ms, ofrf] = modalfit(frf, freq, fs, 7, 'PhysFreq', [17.125 107.25 300.438 589.375], 'FitMethod', 'lsrf'); % Selection of model order 7 from the Stabilization Diagram
% to identify the first 4 natural frequencies and their corresponding damping ratios
disp("The first 4 natural frequencies identified using modalfit (Hz):");
disp(fn');
disp("The corresponding damping ratios:");
disp(dmp');
% The 4 identified natural frequencies and their corresponding damping ratios are very close to the initially estimated values.

figure(15)
semilogy(fr(1:np), H(:,7), "r");
hold on
semilogy(freq, abs(ofrf).*(2*pi*freq).^2, "k"); % Validation of the selected model order 
% The reconstructed 7th FRF shows good agreement with the initially estimated FRF around the first 4 resonance peaks.
xlabel("Frequency (Hz)");
ylabel("Magnitude");
axis([0 fs/3 0 max(abs(H(:,7)))])
legend(["FRF with ASD/CSD", "Reconstructed FRF with modalfit"]);
title('Comparison of the original 7th acceleration FRF estimated using ASD/CSD and the FRF reconstructed using modalfit');
grid on
hold off
