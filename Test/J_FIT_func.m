close all; clear all;

% Wczytanie danych z walidacji (dane B)
load("IdentDataC.mat");  % powinny zawierać: t, u, y

% Parametry modelu z identyfikacji na danych A
b1 = 2.833;
b2 = 6.661;
a1 = 2.48;
a2 = 6.763;

% Transmitancja: G(s) = (b1*s + b2) / (s^2 + a1*s + a2)
num = [b1, b2];
den = [1, a1, a2];
G = tf(num, den);

% Interpolacja sygnałów do stałego kroku czasowego
Tp = mean(diff(t));                 % średni krok czasowy
t_new = (t(1):Tp:t(end))';          % nowa siatka czasowa
u_new = interp1(t, u, t_new);      % interpolacja wejścia
y_new = interp1(t, y, t_new);      % interpolacja wyjścia (dla dopasowania czasowego)

% Symulacja odpowiedzi modelu
[ym_hat, ~] = lsim(G, u_new, t_new);

% Obliczenie wskaźnika dopasowania J_FIT
m_hat = mean(y_new) * ones(size(y_new));  % średnia wartość wyjścia
A = norm(y_new - ym_hat);
B = norm(y_new - m_hat);
J_FIT = (1 - A / B) * 100;

% Wyświetlenie wyniku
fprintf('Wskaźnik dopasowania J_FIT = %.2f %%\n', J_FIT);

% Wykresy
figure;

subplot(2,1,1);
plot(t, u, 'b');
title('Sygnał wejściowy u(t)');
xlabel('Czas [s]');
ylabel('u(t)');
grid on;

subplot(2,1,2);
plot(t_new, y_new, 'r');
hold on;
plot(t_new, ym_hat, 'k');
title('Dane i odpowiedź modelu');
xlabel('Czas [s]');
ylabel('Wyjście');
legend('y (rzeczywiste)', 'y_{model}');
grid on;
