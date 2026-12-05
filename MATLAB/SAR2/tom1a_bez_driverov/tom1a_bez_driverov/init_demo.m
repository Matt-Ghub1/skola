    % check through Start, Control Panel and System Device manager port number
    % used for Arduino and put this number (format COMd, or COMdd) manualy 
    % to the command in line 7

    clear all;
    addpath 'C:\Users\matus\Downloads\tom1a_bez_driverov\tom1a_bez_driverov\blks';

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

% sim('demo_fan');

%%
save('cviko9_data.mat');

figure
plot(tout, otacky(:,1), 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('otacky');
grid on; hold on;

plot(tout,w*100,'LineWidth', 1.5)
legend("otacky","skok",'Location','best')