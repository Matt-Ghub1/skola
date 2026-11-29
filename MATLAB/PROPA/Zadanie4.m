clear all
clc

% PARAMAMETRE MODELU:
m1=36;         %neodpruzena hmota [kg]    disky=9.5kg  pneu=8.5 kg zvysok uchytenie kolesa, brzdy kotuc, rameno.
m2=346;         %odpruzena hmota [kg]
c1=0;           %tlmenie pneumatiky [Ns/m]
c2=1620;        %tlmenie tlmica [Ns/m]
k1=185000;      %tuhost pneumatiky [N/m]
k2=24200;       %tuhost pruziny [N/m]
        
dt=0.001;       %vzorkovanie    [s]
tend=4.2;       %cas ukoncenia simulacie    [s]
time=0:dt:tend;  %casovy usek

%%skokova funkcia budenia
h=0.1;         %velkost skoku alebo amplituda sin [m]
tstep=0.2;      %cas skoku  [s]

input=h*heaviside(time-tstep);  %vstup ako STEP

%sim('Zadanie4_sim')

%% prenosovky 

% m=2;  %hmotnost
% c=16;
% k=1400;
% F=140;
% 
% dt=0.001;
% tend=4.2;
% time=0:dt:tend;
% 
% inputF=F*heaviside(time);
% 
% den=[m c k];
% num=1;
% X=tf(num,den)
% 
% x=lsim(X,inputF,time);
% 
% figure(1)
% plot(time,x)
% grid on;
% xlabel('time')
% ylabel('odchylka [m]')
% 
% Fs=1/dt;
% L=length(inputF);
% f=Fs*(0:(L/2))/L;    %frekvencne pasmo
% 
% abs_F=abs(fft(x))/L;
% 
% Fa=2*abs_F(1:(L/2+1));  %zmena odvhylka

% figure(2)
% plot(f, Fa)
% grid on
% xlabel('frequency [Hz]')
% ylabel('vychylka [m]')
% xlim([0 20])
% ylim([0 0.01])

%% Koniec cvicenia

%% Zadanie

%menovatele

A0=k1*k2;
A1=c2*k1;
A2=m1*k2+m2*(k1+k2);
A3=(m1+m2)*c2;
A4=m1*m2;

B0=k1*k2;
B1=c2*k1;

%citatel pre hmotu 1
C0=k1*k2;
C1=c2*k1;
C2=m2*k1;

D2=(m1+m2)*k1*k2;
D3=(m1+m2)*c2*k1;
D4=m1*m2*k1;

%% prenosove funkcie
den= [A4 A3 A2 A1 A0];
numX1= [C2 C1 C0];
numX2= [B1 B0];
numA1= [C2 C1 C0 0 0];
numA2= [B1 B0 0 0];
numFd= [D4 D3 D2 0 0];

G_x1 = tf(numX1, den)
G_x2 = tf(numX2, den)
G_a1 = tf(numA1, den)
G_a2 = tf(numA2, den)
G_Fd = tf(numFd, den)



%% riesenie prenosovych funkcii (lsim)

x1   = lsim(G_x1, input, time);
x2   = lsim(G_x2, input, time);
a1   = lsim(G_a1, input, time);
a2   = lsim(G_a2, input, time);
Fdyn = lsim(G_Fd, input, time);


%% grafy
figure(1)
plot(time, x1); hold on; plot(time,x2);
grid on
xlabel('time')
ylabel('odchylka [m]')
legend('x1','x2')

figure(2)
plot(time, a1); hold on; plot(time,a2);
grid on
xlabel('time')
ylabel('zrychlenie [m/s^2]')
legend('a1','a2')

figure(3)
plot(time, Fdyn)
grid on
xlabel('time')
ylabel('dynamicka sila')
legend('dynamicka sila')
%% frekvencnu oblast (sila a zrychlenia (a1,a2,Fdyn))  abs(fourierova trans) 
Fs = 1/dt;                     
L  = length(input);             
f  = Fs*(0:(L/2))/L;


abs_Fa1=abs(fft(a1))/L;
abs_Fa2=abs(fft(a2))/L;
abs_FFd=abs(fft(Fdyn))/L;

Fa1= 2*abs_Fa1(1:(L/2+1));
Fa2= 2*abs_Fa2(1:(L/2+1));
FFd= 2*abs_FFd(1:(L/2+1));   %zmena odvhylka


%% grafy frekv oblasti    polovica frekv, pasma, a vykreslit


figure(4)
plot(f, Fa1,f, Fa2)
grid on
xlabel('frekvencia [Hz]')
ylabel('amplituda a [m/s^2]')
legend('a1 kolesa','a2 karoseria')
xlim([0 100])


figure(5)
plot(f, FFd)
grid on
xlabel('frequency [Hz]')
ylabel('amplituda Fd [N]')
legend('dynamicka sila')
xlim([0 100])

w01= sqrt((k1+k2)/m1);
f01= w01 / (2*pi)   % vlastna frekvencia napravy [Hz]
w02= sqrt((k2/m2));
f02= w02 / (2*pi)   % vlastna frekvencia karoserie [Hz]