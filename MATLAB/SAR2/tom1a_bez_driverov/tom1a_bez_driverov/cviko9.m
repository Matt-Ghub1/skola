clear; close all; clc

load('data.mat')
figure
plot(tout, rpm(:,1), 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('otacky');
grid on; hold on;

plot(tout,w*100,'LineWidth', 1.5)
xlim([19.95 40])
ylim([5250 7000])
legend("otacky","skok",'Location','best')

K=6425-5250
y63=K*0.632
D=0.1;
T=21.0732-19.95-D;

mojatf = tf(K,[T 1],"InputDelay", D)

T1= 21.0732;


K=1171;
T=1.02
adamtf = tf(K,[T 1],"InputDelay", D)


a=1/T
Ks=K/T
Tc=0.5;     %urcujem na zaklade rychlosti systemu

KP=((1/Tc)-a)/Ks

porucha=6425/10;

%% data 2
clear, clc, close all;

load('data2.mat')




