clear all; close all;

% Prawdziwa transmitancja (Gray-box)
s = tf('s');
b1 = 2.833; b2 = 6.661; a1 = 2.48; a2 = 6.763;
G0 = (b1*s + b2) / (s^2 + a1*s + a2);

% (1, 2)
Tp=0.01;
N=3000-500;

load("IdentDataA.mat");

y=y(500:N);
u=u(500:N);
t=t(500:N);

tend = (N-1)*Tp;

figure(1);
plot(t, y, 'Color', 'r');
grid on;
figure(2);
plot(t, u, 'Color', 'b');
grid on;

% (3)
U = fft(u) * Tp;
Y = fft(y) * Tp;
U_mod = 2 * abs(U) / (N * Tp);
Y_mod = 2 * abs(Y) / (N * Tp);

k = (0:N-1)';
Omega_N = 2*pi()/N * k;
omega = Omega_N / Tp;

% estymator ETFE
G_etfe = 20*log10(abs(Y ./ U)); 

figure(3);
semilogx(omega(1:N/2), G_etfe(1:N/2), 'Color', 'b');
hold on;

Mw = 200;
gamma = Mw;
Gamma = 2*gamma + 1;

% KORELACJA uu
D = [u(:) u(:)];
tau_range = -(N-1):(N-1);
r_uu = zeros(length(tau_range),1);
for idx = 1:length(tau_range)
    tau = tau_range(idx);
    r_uu(idx) = Covar(D, tau);
end

% KORELACJA yu
D = [y(:) u(:)];
r_yu = zeros(length(tau_range),1);
for idx = 1:length(tau_range)
    tau = tau_range(idx);
    r_yu(idx) = Covar(D, tau);
end

% Okno Hanninga
tau = -Mw:Mw;
w = 0.5 * (1 + cos(pi * tau / Mw));

r_uu_w = r_uu(1:2*Mw+1) .* w';
r_yu_w = r_yu(1:2*Mw+1) .* w';

% PSI
PSI_yu = fft(r_yu_w) * Tp;
PSI_uu = fft(r_uu_w) * Tp;
G = PSI_yu ./ PSI_uu;
ABS_G = 20*log10(abs(G));

Omega_Mw = 2*pi() / Gamma * (0:Gamma-1)';
omega_Mw = Omega_Mw / Tp;

semilogx(omega_Mw(1:Mw/2), ABS_G(1:Mw/2), 'Color', 'r');

% --- Dodanie prawdziwej transmitancji ---
[mag_true, phase_true, w_true] = bode(G0, omega(1:N/2));
mag_true = squeeze(20*log10(mag_true));
phase_true = squeeze(phase_true);

semilogx(omega(1:N/2), mag_true, 'Color', 'g');
legend('Bode Amp (ETFE)', 'Bode Amp (Korelacyjny)', 'Bode Amp (Prawdziwy)');
grid on;

% --- Faza ---
figure(4)
G_etfe_cmplx = Y ./ U;
phase_etfe = rad2deg(angle(G_etfe_cmplx));
semilogx(omega(1:N/2), phase_etfe(1:N/2), 'Color', 'b');
hold on;

PHASE_G = rad2deg(angle(G));
semilogx(omega_Mw(1:Mw/2), PHASE_G(1:Mw/2), 'Color', 'r');

semilogx(omega(1:N/2), phase_true, 'Color', 'g');
legend('Bode Phase (ETFE)', 'Bode Phase (Korelacyjny)', 'Bode Phase (Prawdziwy)');
grid on;
