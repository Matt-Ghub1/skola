clc
close all

m=1280;
Sx=1.804*1.423*0.8;              %%celna plocha, vplyv celnej plochy ak sa meni
Cx=0.34;                    %%odpor vzduchu
f=0.02;                   %%koeficient valivy
stup=0:0.05:0.3;

g=9.81;
ro=1.25;    %hustota vzduchu
Fg=m*g;

%% Odpor vzduchu
vkm=0:10:250;
v=vkm./3.6;

Ovzd = 0.5.*ro.*Cx.*Sx.*v.^2

%% Odpor stupania

%stup_percent=tan(alfa)=(h/L)*100
alfa=atan(stup);

Os= Fg*stup

%% Valivy odpor

Of = Fg*f*cos(alfa)

%% Celkovy jazdny odpor

F= Os' + Ovzd + Of'   %sucet vsetkych odporov

%% Hnaci vykon
P = F.*v                         % hnací výkon [W]

figure(1)
plot(vkm, F/1000, 'LineWidth', 1.5)
grid on
xlabel('Rýchlosť [km/h]')
ylabel('Hnacia sila [kN]')
title('Hnacia sila v závislosti od rýchlosti')
legend('stupanie 0%','stupanie 5%','stupanie 10%','stupanie 15%','stupanie 20%','stupanie 25%','stupanie 30%','Location','best')

figure(2)
plot(vkm, P/1000, 'LineWidth', 1.5)
grid on
xlabel('Rýchlosť [km/h]')
ylabel('Hnací výkon [kW]')
title('Hnací výkon v závislosti od rýchlosti')
legend('stupanie 0%','stupanie 5%','stupanie 10%','stupanie 15%','stupanie 20%','stupanie 25%','stupanie 30%','Location','best')
