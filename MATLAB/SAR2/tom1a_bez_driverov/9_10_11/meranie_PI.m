close all; clc; clear;
load("data.mat")

i_t20 = find(tout <= 20, 1, 'last');
rpmPB = rpm(i_t20:end) - rpm(i_t20);
toutPB = tout(i_t20:end)-tout(i_t20);

figure
plot(tout, rpm, DisplayName="Otačky"); grid on; hold on;
plot(tout, w*100, DisplayName="u"); hold on;
xlabel("Čas [s]"); ylabel("RPM"); title("Otáčky v PB posunuté do 0");
legend(Location="best");

figure
plot(toutPB, rpmPB, DisplayName="Otačky"); grid on; hold on;
xlabel("Čas [s]"); ylabel("RPM"); title("Otáčky v PB posunuté do 0");
legend(Location="best");

D = 0.1; % Dopravné oneskorenie

i_63 = find(rpmPB <= rpmPB(end)*0.63, 1, 'last');

T = toutPB(i_63);

Td = 1.06;
T = Td-D;
K = rpmPB(end)/20;

fprintf("Zosilnenie K = %.3f, časová konštanta T = %.3f s\n", K, T);

Ks = K/T
a = 1/T

Tc = 0.8;
KP = ((1/Tc)-a)/Ks

porucha = 10;

Gs = tf(Ks, [1 a], "InputDelay", D)

figure
plot(toutPB, rpmPB, 'r', DisplayName="Otačky"); grid on; hold on;
step(20*Gs); %axis([0 20 0 1200]);
xlabel("Čas [s]"); ylabel("RPM"); title("Otáčky v PB posunuté do 0 (Modelovaný a Reálny systém)");
legend("Real", "Model", Location="best");
grid on;

    %% inicializácia pre meranie skutočného modelu
    addpath 'C:\Users\adamc\Desktop\Skolske_veci\Vysoka_skola\SAR2\CV9\blks';

    % com = 'COM12';  % com port ('COM19' - windows or '/dev/ttyACMX' - linux)
    delete(instrfind({'Port'},{com}));
    baud = 250000;  % baud rate 

    t_sim = 40;    % simulation time
    Ts = 0.05;      % time periode

    fTt = 0.05;     % filter time constant for temperature (0.05s - 10s)
    fTl = 0.05;     % filter time constant for light intensity (0.05s - 10s)
    fTf = 0.1;      % filter time constant for light intensity (0.1s - 10s)
%% PI Regulátor
load("PID_Data.mat");
Kc = (2-a*Tc)/(Ks*Tc);
Ti = Tc*(2-a*Tc);
Ki = 1/Ti;

lamb = 0.5;
Tc = 1/lamb;
Kc = T/(K*(Tc+D));
Ti = T;
Ki = 1/Ti;