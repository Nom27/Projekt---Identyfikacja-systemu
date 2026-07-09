clear all; close all;

load("IdentDataA.mat");
 
Tp=0.01;
N=3000-500;
tend=N*Tp; %czas symualcji

y=y(500:N);
u=u(500:N);
t=t(500:N);

figure(1);
plot(t, y, 'Color', 'r');
grid on;
figure(2);
plot(t, u, 'Color', 'b');


% (3)
M=1000; %M=30/Tp

%KORELACJA%
D = [y(:) u(:)];

tau_range = 0:(N-1);
%tau_range = -(N-1):(N-1);
r_yu = zeros(length(tau_range),1);

for idx = 1:length(tau_range)
    tau = tau_range(idx);
    r_yu(idx) = Covar(D, tau);
end

D2 = [u(:) u(:)];

r_uu = zeros(length(tau_range),1);

for idx = 1:length(tau_range)
    tau = tau_range(idx);
    r_uu(idx) = Covar(D2, tau);
end

%KORELACJA%

R_uu = zeros(M, M);

for j = 1:M
    for i = 1:M
        R_uu(i+j-1, i) = r_uu(j);
        R_uu(i, i+j-1) = r_uu(j);
    end
end
R_uu=R_uu(1:M,1:M);
r_yu_M=r_yu(1:M);

g_M=(1/Tp) * pinv(R_uu) * r_yu_M;

g_M2=(1/Tp) * r_yu_M / r_uu(1); %porównanie

for i = 1:M
    h_M(i)=Tp*sum(g_M(1:i));
end
for i = 1:M
    h_M2(i)=Tp*sum(g_M2(1:i));
end

figure(3);
stem([0.01:Tp:length(h_M)*Tp], h_M, 'Color', 'r');
xlim([0 4]);  % tylko pierwsze 4 sekundy
% hold on;
% stem([0.01:Tp:length(h_M2)*Tp], h_M2, 'Color', 'b');
grid on;
b1 = 2.833; b2 = 6.661; a1 = 2.48; a2 = 6.763;
sys=tf([b1 b2], [1 a1 a2])
hold on;
step(sys);
legend;

figure(4);
stem([0.01:Tp:length(g_M)*Tp], g_M, 'Color', 'r');
hold on;
impulse(sys);