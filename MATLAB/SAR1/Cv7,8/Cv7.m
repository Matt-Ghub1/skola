clear, clc
%       % parametre pre nadrz
% S=28; %plocha prierezu valcovej nadrze v cm2 
% S0 = 0.07; %plocha vytokoveho prierezu druhej nadrze v cm2 (prva nadrz ma vytokovy prierez 10*S0
% g = 981; % v cm/s^2
% mi=0.63; % vytokovy koeficient
% Tsim=1000
% 
% Q=0:0.5:8; 
% 
% for i=1:length(Q) 
%     Q1=Q(i);
%     sim('Schema_nadrz')
%     H(i)=h(end);
% end

load prevodovka_CV8.mat
table(Q',H','VariableNames',{'Q1' ,'h'})

figure
plot(Q,H,'bx','LineWidth',2.5)
xlabel('Q1 (vstupny prietok)')
ylabel('H (Vyska hladiny)')


% 4. Vyber PB=[Q10,h0]=[6, 9.4346]
Q10=6
h0=9.4346

hold on
grid on
plot(Q10,h0,'ro','LineWidth',3)
legend('PB','Data','location','Best')

% 5.
steptime=1000;
Tsim=2000;
tvz_zapisu=0.1;
sim("prevodovka.slx")
figure
plot(cas,h,'b-','LineWidth',2)
grid on
xlabel('cas')
ylabel('h')
title('Prechodova charakteristika v okoli bodu')

% vyber len experimentu z celeho merania
ind=find(cas>steptime);
ind(1)
cas_posunutia=cas(ind)-cas(ind(1));
h_posunutia=h(ind)-h(ind(1));
figure
plot(cas_posunutia,h_posunutia,'LineWidth',2)
grid 

Gs=tf(3.4,[94.5,1])
sim("prevodovka_CV9.mdl")
figure
plot(cas,h_nel,'b-','LineWidth',2.5)
hold on
grid on
plot(cas,h_lin,'g-','LineWidth',2)
xlabel('cas')
ylabel('h')
title('Porovnanie prechodovych char. v okoli PB')
legend('Nelinearizovany model','Linearizovany model','location','Best')

%% Cvicenie 8
[GR, info]=pidtune(Gs, 'PI')
P=GR.Kp
I=GR.Ki
D=GR.Kd

load
P=C.Kp
I=C.Ki
D=C.Kd

Guro=feedback(GR*Gs,1)
figure
step(Guro)
koreneURO=pole(Guro)

sim("schema_URO.mdl")
figure
plot(cas,h_nel,'b-','LineWidth',2.5)
hold on
grid on
plot(cas,h_lin,'g-','LineWidth',2)
xlabel('cas')
ylabel('h')
title('Porovnanie prechodovych char. v okoli bodu s PID regulatorom')
legend('Nelinearizovany model s PID','Linearizovany model s PID','location','Best')

figure
plot(cas,u_nel,'b-','LineWidth',2.5)
grid on
hold on
plot(cas,u_lin,'g-','LineWidth',2)
xlabel('cas')
ylabel('h')
title('Porovnanie prechodovych char. v okoli bodu s PID regulatorom u(t)')
legend('Nelinearizovany model s PID','Linearizovany model s PID','location','Best')

figure
plot(cas,e_nel,'b-','LineWidth',2.5)
hold on
grid on
plot(cas,e_lin,'g-','LineWidth',2)
xlabel('cas')
ylabel('h')
title('Porovnanie prechodovych char. v okoli bodu s PID regulatorom e(t)')
legend('Nelinearizovany model s PID','Linearizovany model s PID','location','Best')


% pidTuner, plant-import, gs, potom treba ulozit zregulovane, loadnut to
% tam kde je PID regulator, pridat to za to, vymenit GR za C

