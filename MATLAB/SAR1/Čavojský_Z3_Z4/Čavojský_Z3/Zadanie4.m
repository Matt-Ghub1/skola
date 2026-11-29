clc, close all

m=3.83*10^-3;
A=5.7*10^-3;
C=0.74;
ro=1.23;
g=9.81;

K=14.5242; Tau1=0.1628 ;Tau2=0.1628
Porig=0.1250; Iorig=0.05;
G1=tf(K,conv([Tau1 1 0],[Tau2 1]))

PIreg=pid(Porig,Iorig)

Guro=feedback(PIreg*G1,1)
step(Guro)

time=0:0.1:40;  %doplniť vlastné hodnoty
[y0,tout]=step(Guro,time);
stepinfo(y0,tout,"SettlingTimeThreshold",0.05) %0.05 nam udava trvalu reg. odchylku (v nasom pripade 5%), z grafu potrebujeme SettlingTime a Overshoot

%pidTuner
load regulatory
Guro1=feedback(PIDreg1*G1,1)
hold on
step(Guro1)
[y1,tout]=step(Guro1,time);
stepinfo(y1,tout,"SettlingTimeThreshold",0.05)

Guro2=feedback(PIDreg2*G1,1)
hold on
step(Guro2)
[y2,tout]=step(Guro2,time);
stepinfo(y2,tout,"SettlingTimeThreshold",0.05)
grid on
title('Regulované priebehy')
legend('Pôvodný priebeh','PID Regulator 1','PID Regulator 2','Metoda 2','Location','best')

% Tabuľka výsledkov
% Získanie stepinfo pre každý priebeh
info0 = stepinfo(y0, tout, "SettlingTimeThreshold", 0.05);
info1 = stepinfo(y1, tout, "SettlingTimeThreshold", 0.05);
info2 = stepinfo(y2, tout, "SettlingTimeThreshold", 0.05);

% Získanie parametrov z PIDreg1 a PIDreg2
P1 = PIDreg1.Kp;
I1 = PIDreg1.Ki;
P2 = PIDreg2.Kp;
I2 = PIDreg2.Ki;


% Zostavenie tabuľky
Nazov        = ["Pôvodný PI"; "PID Regulator 1"; "PID Regulator 2"];
P_hodnoty    = [Porig;  P1;  P2];
I_hodnoty    = [Iorig;  I1;  I2];
SettlingTime = [info0.SettlingTime; info1.SettlingTime; info2.SettlingTime];
Overshoot    = [info0.Overshoot;    info1.Overshoot;    info2.Overshoot];
T = table(Nazov, P_hodnoty, I_hodnoty, SettlingTime, Overshoot, ...
    'VariableNames', {'Regulátor', 'P', 'I', 'SettlingTime_s', 'Overshoot_pct'});
disp(T);

%navrh SIMC regulatora
T1=Tau1+Tau2;
Td=T1;
k1=4;
Tw=T1/1;
Ti=k1*Tw;
P=1/(K*Tw);
I=P/Ti;
D=P*Td;

PID_SIMC=pid(P,I,D) 

Guro_SIMC=feedback(PID_SIMC*G1,1);  %s tymto sa treba pohrať aby mal pekny priebeh
step(Guro_SIMC)
[y_SIMC,tout_SIMC]=step(Guro_SIMC,time);
stepinfo(y_SIMC,tout_SIMC,"SettlingTimeThreshold",0.05) 
legend('PI reg','PIDreg1','PIDreg2','PID_SIMC','Location','best')

figure
hold on
grid on
plot(time,y0,LineWidth=2,DisplayName='PIreg')
plot(time,y1,LineWidth=2,DisplayName='PIDreg1')
plot(time,y2,LineWidth=2,DisplayName='PIDreg2')
plot(time,y_SIMC,LineWidth=2,DisplayName='PID_SIMC')
legend(Location='best')
xlabel('Time (s)');
ylabel('Response');
yline(0.95,Color='k',DisplayName='Interval')
yline(1.05,Color='k',DisplayName='off')


% 1 regulator
 P=PIDreg1.Kp
 I=PIDreg1.Kp
 D=PIDreg1.Kp
 sim("NelinearSim.slx")

 y1lin= yLinSim; u1lin=uLinSim; e1lin=eLinSim; cas1=timeSim
 y1nelin= yNelinSim; u1nelin=uNelinSim; e1nelin=eNelinSim; cas1=timeSim

figure
hold on
grid on
plot(cas1,y1lin,'b',LineWidth=1.5,DisplayName='y1lin')
plot(cas1,y1nelin,'b--',LineWidth=1.5,DisplayName='y1nelin')

P=PIDreg2.Kp;
I=PIDreg2.Ki;
D=PIDreg2.Kd;
sim("NelinearSim.slx")
y2lin=yLinSim; u2lin=uLinSim; e2lin=eLinSim; cas2=timeSim;
y2nelin=yNelinSim; u2nelin=uNelinSim; e2nelin=eNelinSim;


hold on
plot(cas2,y2lin,'r' ,LineWidth=1.2,DisplayName='y2lin')
plot(cas2,y2nelin,'r--',LineWidth=1.2,DisplayName='y2nelin')

P=PID_SIMC.Kp;
I=PID_SIMC.Ki;
D=PID_SIMC.Kd;
sim("NelinearSim.slx")
y3lin=yLinSim; u3lin=uLinSim; e3lin=eLinSim; cas3=timeSim;
y3nelin=yNelinSim; u3nelin=uNelinSim; e3nelin=eNelinSim;

hold on
plot(cas3,y3lin,'g',LineWidth=1.3,DisplayName='y3lin')
plot(cas3,y3nelin,'g--',LineWidth=1.3,DisplayName='y3nelin')
plot(cas3,w,'black',LineWidth=2,DisplayName='žiadaná hodnota')
xlabel('Time (s)');
ylabel('Response');
legend(Location='best')
title('Porovnanie regulovaných chrakteristík')

load("Schema_Zad4_hodnoty.mat")
figure
hold on
grid on
plot(time,y3nelin,LineWidth=2,DisplayName='PID_SIMC')
plot(time,y,DisplayName='výška')
xlabel('Time (s)');
ylabel('Response');
legend(Location='best')
title('Porovnanie Simulovaného a Reálneho priebehu')

figure
plot(time,u,DisplayName='PWM reálne')
xlabel('Time (s)');
ylabel('PWM');
grid on
legend(Location='best')
title('Porovnanie Simulovaného a Reálneho priebehu')

pole(Guro_SIMC);
Gyw=Guro_SIMC;
Gew=feedback(1, G1*Guro_SIMC);
Guw=feedback(Guro_SIMC, G1);

gain(Gyw)
gain(Gew)
gain(Guw)