clc, close all

m=3.8310^-3;
A=5.710^-3;
C=0.74;
ro=1.23;
g=9.81;


K=14.5242; Tau1=0.1628 ;Tau2=0.1628
P=0.1250; I=0.05;
G1=tf(K,conv([Tau1 1 0],[Tau2 1]))

PIreg=pid(P,I)

Guro=feedback(PIreg*G1,1)
step(Guro)

time=0:0.1:40;  %doplniť vlastné hodnoty
[y0, tout]=step(Guro,time);
stepinfo(y0,tout,"SettlingTimeThreshold",0.05) %0.05 nam udava trvalu reg. odchylku (v nasom pripade 5%)

%pidTuner
hold on

load regulatorypid
Guro1=feedback(PIDreg1*G1,1);
step(Guro1)
[y1,tout1]=step(Guro1,time);
stepinfo(y1,tout1,"SettlingTimeThreshold",0.05) 


Guro2=feedback(PIDreg2*G1,1);
step(Guro2)
[y2,tout2]=step(Guro2,time);
stepinfo(y2,tout2,"SettlingTimeThreshold",0.05) 

%Navrh SIMC regulatora
T1=Tau1+Tau2;
Td=T1;
k1=4;
Tw=T1/1;
Ti=k1*Tw;
P=1/(K*Tw);
I=P/Ti;
D=P*Td;

PID_SIMC=pid(P,I,D) 

Guro_SIMC=feedback(PID_SIMC*G1,1);
step(Guro_SIMC)
[y_SIMC,tout_SIMC]=step(Guro_SIMC,time);
stepinfo(y_SIMC,tout_SIMC,"SettlingTimeThreshold",0.05) 

figure
hold on
plot(time,y0,LineWidth=2,DisplayName='PIreg')
plot(time,y1,LineWidth=2,DisplayName='PIDreg1')
plot(time,y2,LineWidth=2,DisplayName='PIDreg2')
plot(time,y_SIMC,LineWidth=2,DisplayName='PID_SIMC')
xlabel('Time (s)');
ylabel('Response');
title('Prechodove charakteristiky URO')
legend('PI reg','PIDreg1','PIDreg2','PID_SIMC','Location','best')
grid on
yline(0.95,Color='k',DisplayName='Interval')
yline(1.05,Color='k',DisplayName='off')

%prvy regulator
P=PIDreg1.Kp;
I=PIDreg1.Ki;
D=PIDreg1.Kd;
sim("PIDschema.slx")
y1lin=yLinSim; u1lin=uLinSim; e1lin=eLinSim; cas1=timeSim;
y1nelin=yNelinSim; u1nelin=uNelinSim; e1nelin=eNelinSim;

figure
hold on
plot(cas1,y1lin,'b',LineWidth=1,DisplayName='reg1lin')
plot(cas1,y1nelin,'b--',LineWidth=1,DisplayName='reg1nelin')
plot(cas1,w,'black',LineWidth=1.5,DisplayName='ziadana hodnota')
xlabel('Time (s)');
ylabel('Response');

P=PIDreg2.Kp;
I=PIDreg2.Ki;
D=PIDreg2.Kd;
sim("PIDschema.slx")
y2lin=yLinSim; u2lin=uLinSim; e2lin=eLinSim; cas2=timeSim;
y2nelin=yNelinSim; u2nelin=uNelinSim; e2nelin=eNelinSim;


hold on
plot(cas1,y2lin,'r',LineWidth=1,DisplayName='reg2lin')
plot(cas1,y2nelin,'r--',LineWidth=1,DisplayName='reg2nelin')

P=PID_SIMC.Kp;
I=PID_SIMC.Ki;
D=PID_SIMC.Kd;
sim("PIDschema.slx")
y3lin=yLinSim; u3lin=uLinSim; e3lin=eLinSim; cas3=timeSim;
y3nelin=yNelinSim; u3nelin=uNelinSim; e3nelin=eNelinSim;

hold on
plot(cas1,y3lin,'g',LineWidth=1,DisplayName='SIMClin')
plot(cas1,y3nelin,'g--',LineWidth=1,DisplayName='SIMCnelin')
legend(Location='best')
title('Porovnanie regulatorov a ich charakteristik')
