close all; clear all; clc;

load("IdentDataA.mat");
u_sim_A = [t, u];
y_sim_A = [t, y];
load("IdentDataB.mat");
u_sim_B = [t, u];
y_sim_B = [t, y];
load("IdentDataC.mat");
u_sim_C = [t, u];
y_sim_C = [t, y];
% a1_now=0; a2_now=0; b1_now=0; b2_now=0;
% 
% N = floor(length(t) / 2);
% t_est = t(1:N);
% u_est = u(1:N);
% y_est = y(1:N);
% u_sim_est = [t_est, u_est];
% y_sim_est = [t_est, y_est];
% 
% t_wer=t_est;
% u_wer = u(N+1:end); 
% y_wer = y(N+1:end);
% u_sim_wer = [t_wer, u_wer];
% y_sim_wer = [t_wer, y_wer];

global Tp tend Td c1o sigma2e TF
Tp = 0.01;       % okres probkowania
N=3000;
tend = N*Tp;    % horyzont symulacji
% Td = 500;      % czas zmiany parametru obiektu
% c1o = 0.7;     % wielomian C(q)
% sigma2e = 0.1;
TF=8*Tp;

global P_LS slad
p_LS_0 = 0*ones(4, 1);
rho = 100;
P_LS = rho*eye(4); % P(0) = rho*I

slad=0;

global xt % Do metody RIV
xt = [0; 0];
