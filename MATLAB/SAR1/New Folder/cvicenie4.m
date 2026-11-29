close all
G1=tf(5,[3 1]);
G2=tf(5,[3 1],'iodelay',2);

step(G1,G2)
legend('G1','G2','Location','best')
[h1,t1]=step(G1);
figure, plot(t1,h1,'r','LineWidth',2)

[h2,t2]=step(G1,14);
hold on, plot(t2,h2,'m-',LineWidth=2)

[h3,t3]=step(G1,0:1:14);
plot(t3,h3,'go',LineWidth=2)
%stepinfo(G1), to je na identifikaciu casu nabehu a roznych paramterov
G1info=stepinfo(G1);
G1info;
G1info.RiseTime

clear, clc,
load prech_aperiod.mat
plot(t,y,'bo-','LineWidth',2)
hold on
%I. metôda G(s)= K/(T1*s+1)*exp(-D*s)
K=3;   %ustálená hodnota
D=0;    %odcitana hodnota z grafu, bez oneskorenia
y63=K*0.632    %odcitame z grafu hodnotu na xovej osi cize cas, lebo zistujeme T1
T1=0.616;
G1=tf(K,[T1 1],'iodelay',D);
% step(G1,'r')
[h1,t1]= step(G1);
plot(t1, h1, 'r', 'LineWidth', 2);
legend('Data','1.rad',Location='best')
grid on

%% IX Trojbodová metôda 
figure
plot(t,y,'bo-','LineWidth',2)
hold on
K=2;    %odcitane
y009=K*0.09;
y026=K*0.26;
y070=K*0.70;
t009=0.1181;    %odcitali sme pre y009
t026=0.2484;    %odcitali sme pre y026
t070=0.7165;    %%odcitali sme pre y070

D=2*t009-t026
if D<0, D=0, end
B=0.83*t070-0.24*t026+0.48*t009
C=4*(t026-t009)^2
T1=(B+sqrt(B^2-4*C))/2
T2=(B-sqrt(B^2-4*C))/2
G2=tf(K,conv([T1 1],[T2 1]),'iodelay',D)
[h2,t2]= step(G2);
plot(t2, h2, 'r', 'LineWidth', 2);
legend('Data','Trojbodova m.(IX)',Location='best')

%% strejcova metodafigure
figure
plot(t,y,'bo-','LineWidth',2)
hold on
Tu=0.05;
Tn=0.8-Tu;
tau=Tu/Tn   %robime A metodu a lebo tau=0.0667 a teda je mensie ako 1, ak by bolo vacsie tak pouzivame metodu B


ynorm=y/K
hold on 
plot(t,ynorm,'r')
% CVIKO 5

t1=0.7552   %0.72ynormovane z grafu
T1pT2=t1/1.2564
t2=0.3574*(T1pT2)
yt2=0.2156;
tau2=0.183 %t1/t2 

T2=t2/(0.3574*(1+tau2))
T1=tau2*T2

G3=tf(K,(conv([T1 1],[T2 1])))
figure 
plot(t,y,'bo-',LineWidth=2)
grid on 
hold on
[h3, t3] = step(G3);
plot(t3, h3, 'g', 'LineWidth', 2);
legend('Data', 'strejcova metoda', 'Location', 'best');

Gp=