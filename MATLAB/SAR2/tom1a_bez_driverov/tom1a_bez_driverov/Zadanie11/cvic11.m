

load('meranie_P_bez_kompenzaciou.mat')
TD=0.1;
Kc=(exp(-1-a*TD)/(Ks*TD))

Tf=0.9;
di=2;       %porucha v podsate skok z 50 na 70 je 20 percent, a z toho 10%, je 2
TC=1.2;



    addpath 'C:\projekty\skola\MATLAB\SAR2\tom1a_bez_driverov\tom1a_bez_driverov\blks';

    com = 'COM7';  % com port ('COM19' - windows or '/dev/ttyACMX' - linux)
    delete(instrfind({'Port'},{com}));
    baud = 250000; % baud rate 

    t_sim = 40;    % simulation time
    Ts = 0.05;     % time periode

    fTt = 0.05;    % filter time constant for temperature (0.05s - 10s)
    fTl = 0.05;    % filter time constant for light intensity (0.05s - 10s)
    fTf = 0.1;     % filter time constant for light intensity (0.1s - 10s)
cas=0;
otacky=0;

%% grafy 
load('meranie_11a_bez_prekmitu.mat')
plot(tout(1:601),rpm11a)
