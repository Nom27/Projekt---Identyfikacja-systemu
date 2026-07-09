clear all; close all; clc;

% Prawdziwa transmitancja (Gray-box)
s = tf('s');
b1 = 2.84; b2 = 5.882; a1 = 2.237; a2 = 6.393;
G0 = (b1*s + b2) / (s^2 + a1*s + a2);

% Parametry
Tp = 0.01;
N = 3000;

% Wczytanie danych
load("IdentDataA.mat");

% Rysowanie sygnałów
figure(1);
plot(t, y, 'r');
title('Sygnał wyjściowy y(t)');
grid on;

figure(2);
plot(t, u, 'b');
title('Sygnał wejściowy u(t)');
grid on;

% (3) Estymacja ETFE
U = fft(u) * Tp;
Y = fft(y) * Tp;
k = (0:N-1)';
Omega_N = 2 * pi / (N * Tp) * k;

G_etfe = 20 * log10(abs(Y ./ U)); 

figure(3);
semilogx(Omega_N(1:N/2), G_etfe(1:N/2), 'b');
hold on;

% Parametry korelacji
Mw = 200;
gamma = Mw;
Gamma = 2 * gamma + 1;

% KORELACJA R_uu
D = [u(:) u(:)];
tau_range = -(N-1):(N-1);
r_uu = zeros(length(tau_range), 1);
for idx = 1:length(tau_range)
    tau = tau_range(idx);
    r_uu(idx) = Covar(D, tau);
end

% KORELACJA R_yu
D = [y(:) u(:)];
r_yu = zeros(length(tau_range), 1);
for idx = 1:length(tau_range)
    tau = tau_range(idx);
    r_yu(idx) = Covar(D, tau);
end

% Okno Hanninga
Mw = round(Mw); % upewniamy się, że to integer
tau = -Mw:Mw;
w = 0.5 * (1 + cos(pi * tau / Mw))';

r_uu_w = zeros(length(tau), 1);
r_yu_w = zeros(length(tau), 1);
for i = 1:length(tau)
    idx = tau(i) + N;
    r_uu_w(i) = r_uu(idx) * w(i);
    r_yu_w(i) = r_yu(idx) * w(i);
end

% Gęstości widmowe mocy
PSI_yu = fft(r_yu_w) * Tp;
PSI_uu = fft(r_uu_w) * Tp;
G = PSI_yu ./ PSI_uu;
ABS_G = 20 * log10(abs(G));
Omega_Mw = 2 * pi / (Gamma * Tp) * (0:Gamma-1)';

% Dodanie wykresów
semilogx(Omega_Mw(1:floor(Mw/2)), ABS_G(1:floor(Mw/2)), 'r');

% Prawdziwy wykres Bodego (amplituda)
w_etfe = Omega_N(1:N/2);
[mag_etfe, phase_etfe_prawdz] = bode(G0, w_etfe);
mag_etfe = squeeze(mag_etfe);
semilogx(w_etfe, 20*log10(mag_etfe), 'k--');
legend('Bode Amp (ETFE)', 'Bode Amp (widmowe)', 'Prawdziwe');
grid on;

% Faza
figure(4);
G_etfe_cmplx = Y ./ U;
phase_etfe = rad2deg(angle(G_etfe_cmplx));
semilogx(Omega_N(1:N/2), phase_etfe(1:N/2), 'b');
hold on;

PHASE_G = rad2deg(angle(G));
semilogx(Omega_Mw(1:floor(Mw/2)), PHASE_G(1:floor(Mw/2)), 'r');

phase_etfe_prawdz = squeeze(phase_etfe_prawdz);
semilogx(w_etfe, phase_etfe_prawdz, 'k--');
legend('Bode Phase (ETFE)', 'Bode Phase (widmowe)', 'Prawdziwe');
grid on;
