
close all,clc
load hodnoty.mat
m=3.83*10^-3;
A=5.7*10^-3;
C=0.74;
ro=1.23;
g=9.81;


y=y1+y2+y3+y4+y5;
y=y/5;
yreal=y;
i1=20*40;
i2=30*40;


figure
plot(time,y,'r','LineWidth',2)
grid on
xlabel('Čas')
ylabel('Výška')
title('Spriemerovaná prechodová charakteristika')
legend('','Metoda 2','Location','best')


y=y(i1:i2)-y(i1);
y=y/100;

time= time(i1:i2);
time=time-time(1);

figure
plot(time,y)
grid on
xlabel('Čas')
ylabel('Výška')
title('Posunutá Spriemerovaná prechodová charakteristika')


global P I
P=0.125;
I=0.05;

K=10/0.5;
tau1=0.2;
tau2=0.2;
par=[K, tau1, tau2];





options= optimoptions('lsqcurvefit', MaxFunctionEvaluations=10000,MaxIterations=3000);
paropt=lsqcurvefit(@prech, par,time,y,[],[],options)
K=paropt(1)
Tau1=paropt(2)
Tau2=paropt(3)

y0=prech(par,time);
yopt=prech(paropt,time);

figure
plot(time,y)
hold on
plot(time,y0,'r')
plot(time,yopt,"green")
legend('Reálny systém','Pôvodné parametre','Optimálne parametre','Location','best')
title('Optimalizácia parametrov modelu')
xlabel('Čas(s)')
ylabel('Výška (mm)')

sim Nelinear.slx

figure
hold on
plot(time2,y_lin)
plot(time2,y_nelin)
plot(time2,yreal)
grid on
legend('Linearizovaný model','Nelinerizovaný model','Real','Location','best')
title('Porovnanie výstupov')
xlabel('Čas(s)')
ylabel('Výška (mm)')


function h=prech(par,t)
global P I 
K=par(1);
tau1=par(2);
tau2=par(3);
Guro=tf(K*[P,I],[tau1*tau2,tau1+tau2,1,K*P,K*I])
h=step(Guro,t);
end


E1_res = sum((y - y0).^2);
E1_tot = sum((y - mean(y)).^2);
kd1 = 1 - E1_res/E1_tot


E2_res = sum((y - yopt).^2);
kd2 = 1 - E2_res/E1_tot

