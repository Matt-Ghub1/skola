clear,close all,

% % parametre pre nadrz
% S=28; %plocha prierezu valcovej nadrze v cm2 
% S0 = 0.07; %plocha vytokoveho prierezu druhej nadrze v cm2 (prva nadrz ma vytokovy prierez 10*S0
% g = 981; % v cm/s^2
% mi=0.63; % vytokovy koeficient
% Tsim=1000;
% 
% Q=0:0.5:8;
% for i=1:length(Q)
%     Q1=Q(i);
%     sim('schema_nadrz')
%     H(i)=h(end);
% end
load prevodovka_cv7.mat
table(Q',H','VariableNames',{'Q1','h'})   

figure
plot(Q,H,'bx')

xlabel('Q1 (vstupny prietok)')
ylabel('h (vyska hladiny)')
title('prevodova charakteristika')
grid on

%4 vyber pracovneho bodu  PB=[Q10,h0]=[6,9.4346]

Q10=6
h0=9.4346

hold on
plot(Q10,h0,'ro')
legend('Data',':PB')

%5 dentifikacia v okoli PB
steptime=1000;
Tsim=2000;
Tvz_zapisu=0.1;
sim("schema_nadrz_precohdovka.slx")
figure
plot(cas,h,'LineWidth',2)
xlabel('cas')
ylabel('h (vyska hladiny)')
title('prechodova charakteristika v okolo PB')
grid on

%vyber len experimentu z celeho merania
ind=find(cas>steptime);
ind(1)
cas_pos=cas(ind)-cas(ind(1));
h_pos=h(ind)-h(ind(1));
figure
plot(cas_pos,h_pos,'LineWidth',2)
grid on