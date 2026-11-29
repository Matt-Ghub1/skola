clc
close all

m=1280;
Sx=1.804*1.423*0.8              %%celna plocha, vplyv celnej plochy ak sa meni
Cx=0.34;                    %%odpor vzduchu
f=0.02;                   %%koeficient valivy
stup=0:0.05:0.3;

g=9.81;
ro=1.25;    %hustota vzduchu
Fg=m*g;

%% Odpor vzduchu
vkm=0:10:250;
v=vkm./3.6

% Vytvorenie kombinacii rychlosti a celnej plochy
[SX,V] = meshgrid(Sx,v);


%Ovzd= 0.5*ro*Cx*Sx*v.^2;
%Ovzd = 0.5*ro*Cx*(Sx.') * (v.^2);  
Ovzd = 0.5.*ro.*Cx.*SX.*V.^2;

figure(1)
plot(vkm,Ovzd)
grid on

%% Odpor stupania

%stup_percent=tan(alfa)=(h/L)*100
alfa=atan(stup)

Os= Fg*stup;

%% Valivy odpor

Of = Fg*f*cos(alfa);

% epsilon = 0.0045;  %pneu-asfalt valivy odpor
% 
% r=(7.5*0.0254)+(0.195*0.65);      %195 65 r15
% fpoc=epsilo/r;

%% Celkovy jazdny odpor

F= Os + Ovzd + Of   %sucet vsetkych odporov

% figure(1)
% plot(vkm,F)
% xlabel('Rýchlosť [km/h]')
% ylabel('Jazdný odpor [N]')
% title('Celkový jazdný odpor vozidla')
% grid on

plot(vkm,f(1,:))
hold on
grid on
plot(vkm,Of(2,:))
plot(vkm,Of(3,:))
plot(vkm,Of(4,:))
plot(vkm,Of(1,:))
plot(vkm,Of(3,:))


%% Hnaci vykon
P = F.* v;                         % hnací výkon [W]
figure(2)
plot(vkm,P)
