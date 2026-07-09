clear; clc;

% Parametry transmitancji
b1 = 2.693; b2 = 7.397; a1 = 2.801; a2 = 7.634; % wszystkie dane
%b1 = 1.182; b2 = 0.04868; a1 = 3.212; a2 = 0.8858; % 2/3 danych

% Transmitancja G(s) = (b1*s + b2) / (s^2 + a1*s + a2)
num = [b1, b2];
den = [1, a1, a2];
G = tf(num, den);

% Parametry symulacji
Tp = 0.01;
N = 3000;

% Wczytanie danych (u, t, y) — zakładam, że w pliku są te zmienne
load("IdentDataB.mat");

% Symulacja wyjścia systemu
t_start = t(1);
t_end = t(end);
N = length(t);

t_new = linspace(t_start, t_end, N)'; % równomierny krok
u_new = interp1(t, u, t_new); % interpolacja sygnału u
[y_sim, tout] = lsim(G, u_new, t_new);

% Wykresy
figure;
subplot(2,1,1);
plot(t, u, 'b');
title('Sygnał wejściowy u(t)');
xlabel('Czas [s]');
ylabel('u(t)');
grid on;

subplot(2,1,2);
plot(t, y, 'r');
title('Dane i model');
xlabel('Czas [s]');
ylabel('wyjście');
grid on;

hold on;
plot(tout, y_sim, 'k');
legend('y','y_{sim}')
grid on;
