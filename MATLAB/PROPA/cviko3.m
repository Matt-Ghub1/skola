clc
close all

m=1280;
Sx=1.804*1.423*0.9              %%celna plocha, vplyv celnej plochy ak sa meni
Cx=0.34;   
g=9,81;
tend = 1800;

%%simulacia WLTP

sim("cvic3WLTPpropa.slx")
figure(1)
tiledlayout(3,1)

nexttile
plot(cas,draha)
xlabel('cas [s]')
ylabel('draha [m]')
title(['Draha'])

nexttile    
plot(cas,rychlost)
xlabel('cas [s]')
ylabel('rychlost [m/s]')
title('Rychlost')

nexttile
plot(cas,zrychlenie)
xlabel('cas [s]')
ylabel('zrychlenie[m/s2]')
title('Zrychlenie')

%% odpory proti pohybu vozidla
Fn=m*g;
f=0.02      %koeficient valiveho odporu
pm=1.25;
theta=1.05;

%% odpor valenia
Of=Fn*f;

%% odpor vzduchu

Ov=0.05*pm*Cx*Sx*rychlost.^2;

%% odpor zrychlenia

% Oz=m*zrychlenie.*theta;

for i=1:1:length(zrychlenie)
    if  zrychlenie(i)<0
        Oz(i)=0;
    else  %zrychlenie(i)>=0
        Oz(i)=m*zrychlenie(i)*theta;
    end
end

%% Sila potrebna na kolesach pocas WLTP

F=Of+Ov+Oz'

figure(2)
plot(cas,F)
xlabel('cas [s]')
ylabel('sila [N]')
title('Sila na kolesach')
grid on

%% vykon na kolesach pocas WLTP

% P=F.*rychlost.;
% 
P_FINAL_SUM=0;
% 
% for j=1:1:length(zrychlenie)
%     if  zrychlenie(j)<0
%         P_IN(j)=0;
%         P_OUT(j)=-F(j)*rychlost(j)*0.3;
%         P_FINAL(j)=P_OUT(i);
%     else  %zrychlenie(j)>=0
%         P_IN(j)=F(j)*rychlost(j)*1.1;
%         P_OUT(j)=0;
%         P_FINAL(j)=P_IN(j);
%     end
%     P_FINAL_SUM=P_FINAL_SUM+P_FINAL(j)
% end

P_IN = zeros(size(rychlost));
P_OUT = zeros(size(rychlost));
P_FINAL = zeros(size(rychlost));

for j=1:1:length(zrychlenie)
    if  zrychlenie(j)<0
        P_IN(j)=0;
        P_OUT(j)=-F(j)*rychlost(j)*0.3;       
    else  %zrychlenie(j)>=0
        P_IN(j)=F(j)*rychlost(j)*1.1;
        P_OUT(j)=0;
    end
    P_FINAL(j)=P_IN - P_OUT(j);
end
