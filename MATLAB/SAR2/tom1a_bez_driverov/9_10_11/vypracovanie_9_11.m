%% Zadanie 9 real
clear; clc; close all;

load("meranie_9_bez_kompenzacie.mat");
t=(0:0.05:30)';
figure(Name="Zadanie 9 a")
subplot(2,1,1)
plot(t, rpm9, LineWidth=2, DisplayName="Bez kompenzácie"); hold on; grid on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout, u9, LineWidth=2, DisplayName="Bez kompenzácie"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best");

load("simulacia_9_bez_kompenzacie.mat")

subplot(2,1,1)
plot(tout, rpm9, ':', LineWidth=2, DisplayName="Sim bez kompenzácie"); hold on; grid on;
plot(tout(1:length(w9)), w9, '--', DisplayName="w"); hold on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout, u9, ':', LineWidth=2, DisplayName="Sim bez kompenzácie"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best");

figure(Name="Zadanie 9 b")

load("meranie_9_s_kompenzaciou.mat");

subplot(2,1,1)
plot(t, rpm9, LineWidth=2, DisplayName="S kompenzáciou a -40%"); hold on; grid on;
subplot(2,1,2)
plot(tout, u9, LineWidth=2, DisplayName="S kompenzáciou a -40%"); hold on;

load("meranie_9_s_kompenzaciou_bezOjebu.mat");

subplot(2,1,1)
plot(t, rpm9, LineWidth=2, DisplayName="S kompenzáciou"); hold on; grid on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout, u9, LineWidth=2, DisplayName="S kompenzáciou"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best");

%% Zadanie 9 simulation
clear; clc;

D = 0.1;
Td = 1.0587;
T = Td-D;
K = 58.5;

Ks = K/T;
a = 1/T;

porucha = 2;

Tc = 0.8;
KP = ((1/Tc)-a)/Ks;



load("simulacia_9_s_kompenzaciou.mat");

subplot(2,1,1)
plot(tout(1:length(rpm9)), rpm9, ':', LineWidth=2, DisplayName="Sim s kompenzáciou"); hold on;
plot(tout(1:length(w9)), w9, '--', DisplayName="w"); hold on;
subplot(2,1,2)
plot(tout(1:length(u9)), u9, ':', LineWidth=2, DisplayName="Sim s kompenzáciou"); hold on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best");

%% Zadanie 10a real
clear; clc;

load("meranie_10a.mat");

% t = tout(:);
% n = length(t);
% 
% rpm = rpm10a(:);
% w   = w10a(:);
% u   = u10a(:);
% 
% % Počet chýbajúcich vzoriek RPM
% chyba = n - length(rpm) - 3;
% 
% % Miesto vloženia: čas v rovnom úseku pred skokom (medzi 0 a 10 s)
% t_vlozenia = 8;                          % [s] uprav podľa potreby
% [~, k] = min(abs(t - t_vlozenia));       % index vloženia
% 
% if chyba > 0
%     % vložené vzorky = hodnota RPM v mieste vloženia (úsek je ustálený)
%     rpm = [rpm(1:k); repmat(rpm(k), chyba, 1); rpm(k+1:end)];
% end

figure(Name="Zadanie 10 a")
t=(0:0.05:30)';
subplot(2,1,1)
plot(t, rpm10a, LineWidth=2, DisplayName="RPM"); hold on; grid on;
title("Výstup"); xlabel("Čas [s]"); ylabel("RPM"); legend(Location="best");

subplot(2,1,2)
plot(tout, u10a, LineWidth=2, DisplayName="Akčný zásah"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas [s]"); ylabel("%"); legend(Location="best");

%% Zadanie 10a simulation
clear; clc;

D = 0.1;
Td = 1.0587;
T = Td-D;
K = 58.5;

Ks = K/T;
a = 1/T;

porucha = 2;

Kc = 1/K;
Ti = T;

load("simulacia_10a.mat")

subplot(2,1,1)
plot(tout(1:length(rpm10a)), rpm10a, ':', LineWidth=2, DisplayName="RPM"); hold on; grid on;
plot(tout, w10a, '--', LineWidth=1.5, DisplayName="w");
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout(1:length(u10a)), u10a, ':', LineWidth=2, DisplayName="Akčný zásah"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best");

%% Zadanie 10b real
clear; clc;

load("meranie_10b_1.mat")
t=(0:0.05:30)';
figure(Name="Zadanie 10 b")
subplot(2,1,1)
plot(t, rpm10b1, LineWidth=2, DisplayName="RPM (lambda = -0.5)"); hold on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout, u10b1, LineWidth=2, DisplayName="Akčný zásah (lambda = -0.5)"); hold on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best");

load("meranie_10b_2.mat");

subplot(2,1,1)
plot(t, rpm10b1, LineWidth=2, DisplayName="RPM (lambda = -1)"); hold on; grid on;
subplot(2,1,2)
plot(tout, u10b1, LineWidth=2, DisplayName="Akčný zásah (lambda = -1)"); hold on; grid on;

load("meranie_10b_3.mat")

subplot(2,1,1)
plot(t, rpm10b1, LineWidth=2, DisplayName="RPM (lambda = -1.5)"); hold on; grid on;
subplot(2,1,2)
plot(tout, u10b1, LineWidth=2, DisplayName="Akčný zásah (lambda = -1.5)"); hold on; grid on;

%% Zadanie 10b simulation
clear;clc;

load("sim_10b_1.mat")
rpm10(601:1:length(tout)) = rpm10(end);
subplot(2,1,1)
plot(tout(1:length(rpm10)), rpm10,':',LineWidth=2, DisplayName="RPM (lambda = -0.5)"); hold on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout(1:length(u_model)), u_model,':',LineWidth=2, DisplayName="Akčný zásah (lambda = -0.5)"); hold on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best");

load("sim_10b_2.mat");
rpm10(601:length(tout)) = rpm10(end);
subplot(2,1,1)
plot(tout(1:length(rpm10)), rpm10,':', LineWidth=2, DisplayName="RPM (lambda = -1)"); hold on; grid on;
subplot(2,1,2)
plot(tout(1:length(u_model)), u_model,':', LineWidth=2, DisplayName="Akčný zásah (lambda = -1)"); hold on; grid on;

load("sim_10b_3.mat")
rpm10(601:length(tout)) = rpm10(end);
subplot(2,1,1)
plot(tout(1:length(rpm10)), rpm10,':', LineWidth=2, DisplayName="RPM (lambda = -1.5)"); hold on; grid on;
plot(tout(1:length(w10)), w10, '--', DisplayName="w"); hold on; grid on;
subplot(2,1,2)
plot(tout(1:length(u_model)), u_model,':', LineWidth=2, DisplayName="Akčný zásah (lambda = -1.5)"); hold on; grid on;

%% Zadanie 11a real
clear; clc;

load("meranie_11a_bez_prekmitu.mat")
t=(0:0.05:30)';
figure(Name="Zadanie 11 a")
subplot(2,1,1)
plot(t, rpm11a, LineWidth=2, DisplayName="RPM bez prekmitu"); hold on; grid on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout, u11a, LineWidth=2, DisplayName="Akčný zásah bez prekmitu"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best"); axis([0 30 0 105]);

load("meranie_11a_s_prekmitom.mat")
subplot(2,1,1)
plot(t, rpm11a, LineWidth=2, DisplayName="RPM s prekmitom"); hold on; grid on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout, u11a, LineWidth=2, DisplayName="Akčný zásah s prekmitom"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best"); axis([0 30 0 105]);

%% Zadanie 11a simulation
clear; clc;

load("sim_11a_bez_prekmitu.mat")

subplot(2,1,1)
plot(tout, rpm11a,':', LineWidth=2, DisplayName="RPM bez prekmitu"); hold on; grid on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout(1:length(u11a)), u11a,':', LineWidth=2, DisplayName="Akčný zásah bez prekmitu"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best"); axis([0 30 0 105]);

load("sim_11a_s_prekmitom.mat")

subplot(2,1,1)
plot(tout, rpm11a,':', LineWidth=2, DisplayName="RPM s prekmitom"); hold on; grid on;
plot(tout(1:length(w11a)), w11a, '--', DisplayName="w"); hold on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout(1:length(u11a)), u11a,':', LineWidth=2, DisplayName="Akčný zásah s prekmitom"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best"); axis([0 30 0 105]);
%% Zadanie 11b real

load("meranie_11b_bez_prekmitu.mat")

figure(Name="Zadanie 11 b")
subplot(2,1,1)
plot(tout(1:length(rpm11)), rpm11, LineWidth=2, DisplayName="RPM bez prekmitu"); hold on; grid on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout(1:length(u11)), u11, LineWidth=2, DisplayName="Akčný zásah bez prekmitu"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best"); axis([0 60 0 105]);

load("meranie_11b_s_prekmitom.mat")

subplot(2,1,1)
plot(tout(1:length(rpm11)), rpm11, LineWidth=2, DisplayName="RPM s prekmitom"); hold on; grid on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout(1:length(u11)), u11, LineWidth=2, DisplayName="Akčný zásah s prekmitom"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best"); axis([0 60 0 105]);

%% Zadanie 11b simulation
load("sim_11b_bez_prekmitu.mat")

subplot(2,1,1)
plot(tout(1:length(rpm11)), rpm11,':', LineWidth=2, DisplayName="RPM bez prekmitu"); hold on; grid on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout(1:length(u11)), u11,':', LineWidth=2, DisplayName="Akčný zásah bez prekmitu"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best"); axis([0 60 0 105]);

load("sim_11b_s_prekmitom.mat")

subplot(2,1,1)
plot(tout(1:length(rpm11)), rpm11,':', LineWidth=2, DisplayName="RPM s prekmitom"); hold on; grid on;
plot(tout(1:length(w11)), w11, '--', DisplayName="w"); hold on;
title("Výstup"); xlabel("Čas"); ylabel("RPM"); legend(Location="best");
subplot(2,1,2)
plot(tout(1:length(u11)), u11,':', LineWidth=2, DisplayName="Akčný zásah s prekmitom"); hold on; grid on;
title("Akčný zásah"); xlabel("Čas"); ylabel("%"); legend(Location="best"); axis([0 60 0 105]);