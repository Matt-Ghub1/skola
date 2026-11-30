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

toutPBD = toutPB(2:end)-toutPB(2);
rpmPBD = rpmPB(2:end) - rpmPB(2);

figure
plot(toutPBD, rpmPBD, DisplayName="Otačky"); grid on; hold on;
xlabel("Čas [s]"); ylabel("RPM"); title("Otáčky v PB posunuté do 0 bez dopravného oneskorenia");
legend(Location="best");

i_63 = find(rpmPBD <= rpmPBD(end)*0.63, 1, 'last');

T = toutPBD(i_63);

T = 1.02;
K = rpmPBD(end)/20;

fprintf("Zosilnenie K = %.3f, časová konštanta T = %.3f s\n", K, T);

Ks = K/T;
a = 1/T;

Tc = 0.6;
KP = ((1/Tc)-a)/Ks;

porucha = 0.06*0.1;

Gs = tf(Ks, [1 a], "InputDelay", D);

figure
plot(toutPB, rpmPB, 'r', DisplayName="Otačky"); grid on; hold on;
step(20*Gs); %axis([0 20 0 1200]);
xlabel("Čas [s]"); ylabel("RPM"); title("Otáčky v PB posunuté do 0 (Modelovaný a Reálny systém)");
legend("Real", "Model", Location="best");
grid on;

    %% inicializácia pre meranie skutočného modelu
    addpath 'C:\Users\adamc\Desktop\Skolske_veci\Vysoka_skola\SAR2\CV9\blks';

    com = 'COM12';  % com port ('COM19' - windows or '/dev/ttyACMX' - linux)
    delete(instrfind({'Port'},{com}));
    baud = 250000;  % baud rate 

    t_sim = 40;    % simulation time
    Ts = 0.05;      % time periode

    fTt = 0.05;     % filter time constant for temperature (0.05s - 10s)
    fTl = 0.05;     % filter time constant for light intensity (0.05s - 10s)
    fTf = 0.1;      % filter time constant for light intensity (0.1s - 10s)

%% PI Regulátor
load("PID_Data.mat");
Kc = 1/K;
Ti = T;
