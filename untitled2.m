
clear;
clc;
close all;

%% Parameters
B       = 0.02;   % Viscous coefficient [Nm.s/rad]
Fc      = 0.15;   % Coulomb friction [Nm]
Fs      = 0.25;   % Static friction level [Nm]
ws      = 2.0;    % Stribeck characteristic speed [rad/s]
we      = 0.05;   % Smoothing speed [rad/s]

%% Angular velocity
w = linspace(-15,15,3000);

%% 1. Viscous friction
tau_viscous = B*w;

%% 2. Coulomb friction
tau_coulomb = Fc*tanh(w/we);

%% 3. Stribeck effect
tau_stribeck = (Fs-Fc).*exp(-(w/ws).^2).*tanh(w/we);

%% Cumulative models
model_1 = tau_viscous;

model_2 = tau_viscous + tau_coulomb;

model_3 = tau_viscous + tau_coulomb ...
          + tau_stribeck;

%% Plot cumulative models
figure;

subplot(2,1,1);
plot(w,model_1,'LineWidth',1.5);
hold on;
plot(w,model_2,'LineWidth',1.5);
plot(w,model_3,'LineWidth',1.5);

grid on;
xlabel('Angular velocity (rad/s)');
ylabel('Friction torque (Nm)');
title('Stribeck Model - Step by Step');

legend('Viscous','Viscous + Coulomb',...
       'Complete Stribeck','Location','best');

%% Individual components
subplot(2,1,2);

plot(w,tau_viscous,'LineWidth',1.5);
hold on;
plot(w,tau_coulomb,'LineWidth',1.5);
plot(w,tau_stribeck,'LineWidth',1.5);

grid on;
xlabel('Angular velocity (rad/s)');
ylabel('Torque (Nm)');
title('Individual Friction Components');

legend('Viscous','Coulomb','Stribeck');
