i0=4.214;
i1=2.559;
i2=1.777;
i3=1.321;
i4=1.028;
i5=0.837;
i6=0.714;

i=[i1 i2 i3 i4 i5 i6] * i0;

% Parametre vozidla a fyzikalne konstanty

m=1280;
Sx=1.804*1.423*0.8;              %%celna plocha, vplyv celnej plochy ak sa meni
Cx=0.34;                    %%odpor vzduchu
f=0.02;                   %%koeficient valivy
stup=0:0.05:0.3;

g=9.81;
ro=1.25;    %hustota vzduchu
Fg=m*g;

% rozmery kolies a pneumatiky
rkolesa = 40.64/200         %delím priemer dvoma a aj 100 aby bol v mteroch
Hpneu = 205*0.55/1000     %205 55 r16 delím 1000kou aby som mal v metroch výšku
Rkp= rkolesa+Hpneu          %celkovy polomer kolesa aj s pneu


%% Nacitanie hodnot Mm z meraneho priebehu a vypocet velicin

Mpriebeh=load("M2_megane3.txt");

Mm=Mpriebeh(:,2);
otacky=Mpriebeh(:,1);
omega=otacky.*2*pi/60;

%vypocet rychlosti prevodovy stupen i0:
vkm=omega .* Rkp .* 3.6; 
vkm1=omega .* Rkp .* 3.6 ./i0;


Pm=Mm.*omega/1000;

Pmax = max(Pm);
Pmi = Pmax*ones(size(otacky));
Mmi=(Pmax*1000)./omega;

%% Vykreslenie Mm a P bez prevodovky podla otacok
figure(1);
clf; 
plot(vkm1, Mm, 'b-', 'LineWidth', 1.5); hold on;
plot(vkm1, Mmi, 'r--', 'LineWidth', 1.5);
axis([0 max(vkm1)*1.1 0 max(Mmi)*1.1]); 
grid on;
xlabel('Rýchlosť [km/h]');
ylabel('Krútiaci moment [Nm]');
legend('priebeh krútiaceho momentu [Nm]', 'priebeh ideálneho krútiaceho momentu [Nm]', 'Location', 'best');
title('Krútiaci moment bez prevodovky');

figure(2);
clf; 
plot(vkm1, Pm, 'b-', 'LineWidth', 1.5); hold on;
plot(vkm1, Pmi, 'r--', 'LineWidth', 1.5);
axis([0 max(vkm1)*1.1 0 max(Pmi)*1.1]);
grid on;
xlabel('Rýchlosť [km/h]');
ylabel('Výkon motora [kW]');
legend('priebeh výkonu [kW]', 'priebeh ideálneho výkonu [kW]', 'Location', 'best');
title('Výkon motora bez prevodovky');

%% Vykreslenie Mm s prevodovkou;

vkmp=vkm./i;
Mmik=((Pmax.*1000)./(vkm./3.6)).*Rkp

figure(3);
clf;
plot(vkmp,Mm.*i); hold on;
plot(vkmp,Mmik);
legend('1. prevod','2. prevod','3. prevod','4. prevod','5. prevod','6. prevod',location='best');
xlabel('Rýchlosť [km/h]');
ylabel('Krutiaci moment na kolesách v [NM]');
hold on
grid on


%% PREPOČTY
% CELKOVÉ PREVODY
%celkovy_prevod = prevod_rozvodovka*prevod_prevodovka

% OTÁČKY KOLIES NA PREVODOCH
%otacky_kolies = otacky_motora/celkovy_prevod

% RÝCHLOSŤ VOZIDLA NA PREVODOCH
%rychlost_vozidla = otacky_kolies*obvod_kolesa
%rychlost kmh = rychlost vozidla * 3.6

% MOMENT NA KOLESÁCH NA PREVODOCH
% moment na kolesach = moment motora * prevodový pomer celkovy

% SILY NA KOLESÁCH NA PREVODOCH
%sila na kolesach = krutiaci moment na kolesach / dynamický polomer


%% VYKRESLENIE PRIEBEHU VÝKONU NA KOLESÁCH OD RÝCHLOSTI [km/h]


%% VYKRESLENIE IDEÁLNEHO A SKUTOČNÉHO PRIEBEHU MOMENTU NA KOLESÁCH OD RÝCHLOSTI [km/h]


%% PILOVY DIAGRAM PREVODOVKY


%% VYKRESLENIE PRIEBEHU SÍL NA KOLESÁCH OD RÝCHLOSTI [km/h]

% Valivy odpor

% Odpor vzduchu

% Odpor stúpanie

% Celkový jazdný odpor - potrebná hnacia sila

% Hnací výkon

% Výpočet max rýchlosti

% Určenie max rýchlosti z priebehov

% Výpočet počtu prevodových stupňov

% Výpočet max stúpavosti

