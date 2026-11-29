clear, clc, close all
load subor36_aperiod.mat
%----------------------------------------------------------
%aproximacia trojobodova metoda
%----------------------------------------------------------
figure
plot(t,y,'b-','LineWidth',2)
hold on
grid on
K=3;    %odcitane
y009=K*0.09;
y026=K*0.26;
y070=K*0.70;
t009=8.4321;    %odcitali sme pre y009
t026=14.1929;    %odcitali sme pre y026
t070=29.2584;    %%odcitali sme pre y070
D1=2*t009-t026;
if D1<0, D1=0; end

B=0.83*t070-0.24*t026+0.48*t009-D1;
C=4*(t026-t009)^2;
T1=(B+sqrt(B^2-4*C))/2;
T2=(B-sqrt(B^2-4*C))/2;
G2=tf(K,conv([T1 1],[T2 1]),'iodelay',D1)
[h2,t2]= step(G2,t);
plot(t2, h2, 'r', 'LineWidth', 2);
plot(t009, y009, 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
plot(t026, y026, 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
plot(t070, y070, 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')

xlabel('čas')
ylabel('výstupné hodnoty')
title('trojbodová metóda')
text(t009 + 1, y009 + 0.05, sprintf('(t=%.2f, y=%.3f)', t009, y009), 'FontSize', 10)
text(t026 + 1, y026 + 0.05, sprintf('(t=%.2f, y=%.3f)', t026, y026), 'FontSize', 10)
text(t070 + 1, y070 + 0.05, sprintf('(t=%.2f, y=%.3f)', t070, y070), 'FontSize', 10)

legend('Data','Trojbodova m.(IX)',Location='best')
hold off

%----------------------------------------------------------
% strejcova metoda
%----------------------------------------------------------

figure
plot(t,y,'b-','LineWidth',2)
hold on
Tu=6;
Tn=36-Tu;
tau=Tu/Tn;

ynorm=y/K;
hold on 
plot(t,ynorm,'r')
n=3;
yi=0.327;
ti=16.206915;
T=ti/(n-1)

G1=tf(K,conv([T 1],conv([T 1],[T 1])))
grid on 
[h1, t1] = step(G1,t);
plot(t1, h1, 'g', 'LineWidth', 2);
plot(ti, yi, 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
text(ti + 1, yi + 0.05, sprintf('(t=%.2f, y=%.3f)', ti, yi), 'FontSize', 10)
legend('Data','y normovana', 'strejcova metoda', 'Location', 'best');

xlabel('čas')
ylabel('výstupné hodnoty')
title('strejcova metóda')
hold off

%----------------------------------------------------------
%I. metôda G(s)= K/(T1*s+1)*exp(-D*s)
%----------------------------------------------------------

figure
plot(t,y,'b-',LineWidth=2)
hold on
K=3;   %ustálená hodnota
D3=0;    %odcitana hodnota z grafu, bez oneskorenia
y63=K*0.632;    %odcitame z grafu hodnotu na xovej osi cize cas, lebo zistujeme T1
T3=26.3313;
G3=tf(K,[T3 1],'iodelay',D3)
[h3,t3]= step(G3,t);
plot(t3, h3, 'r', 'LineWidth', 2);
plot(T3, y63, 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
text(T3 + 1, y63 + 0.05, sprintf('(t=%.2f, y=%.3f)', T3, y63), 'FontSize', 10)
legend('Data','1.rad','Location','best')
xlabel('čas')
ylabel('výstupné hodnoty')
title('I. metóda G(s)= K/(T1*s+1)*exp(-D*s)')
grid on
hold off

%----------------------------------------------------------
%I. zobrazenie všetkých metód v jednom grafe
%----------------------------------------------------------
figure
hold on
grid on
plot(t,y,'b',LineWidth=2);
plot(t2, h2, 'r', 'LineWidth', 1.5);
plot(t1, h1, 'g', 'LineWidth', 1.5);
plot(t3, h3, 'magenta', 'LineWidth', 1.5);
title('všetky aproximácie a dáta pokope')
xlabel('čas')
ylabel('výstupné hodnoty')
legend('Dáta','trojbodová metóda','strejcova metóda','I. metóda','Location','best')
hold off

%-------------------------------------------------------------------------------------
%vypocet KD a E pre kazdu metodu
%-------------------------------------------------------------------------------------

% Strejcova metóda
E1 = sum((y - h1).^2);
rozptyl_dat = sum((y - mean(y)).^2);
kd1 = 1 - E1 / rozptyl_dat;
fprintf('Strejcova metoda:\n')
fprintf('E = %.4f\n', E1)
fprintf('kd = %.6f\n\n', kd1)

% Trojbodova metoda
E2 = sum((y - h2).^2);
kd2 = 1 - E2 / rozptyl_dat;
fprintf('Trojbodova metoda:\n')
fprintf('E = %.4f\n', E2)
fprintf('kd = %.6f\n\n', kd2)

% I. Metoda
E3 = sum((y - h3).^2);
kd3 = 1 - E3 / rozptyl_dat;
fprintf('I. Metoda:\n')
fprintf('E = %.4f\n', E3)
fprintf('kd = %.6f\n\n', kd3) 

%%
%kmitanie

load subor36_2rad.mat
figure
plot(t,y,'b-',LineWidth=2);
xlabel 'čas t'
ylabel 'y(t)'
title 'kmitavý systém'
grid on


tk=[11 21.5 31.5]
A=[32.2322 18.8887 24.4223]

%vypocet pomocnych premennych
a1=A(1)-A(2);
a2=abs(A(2)-A(3));

%vypocet parametrov
theta=log(a2/a1);
b=-theta/sqrt(pi^2 + theta^2)
n=2;
pom=1/(pi*n)*(tk(n+1)-tk(1));
T0=pom*sqrt(1-b^2)

D=1/n*sum(tk(1:n))-(n+1)/(2*n)*(tk(n+1)-tk(1))
if D<0, D=0, end

K=y(end)

G=tf(K,[T0^2 2*b*T0 1],'iodelay',D)

[h1,t1]=step(G);
hold on
plot(t1,h1,'r-',LineWidth=1);
plot(tk(1), A(1), 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
text(tk(1) + 1, A(1) + 0.05, sprintf('(t=%.2f, y=%.3f)', tk(1), A(1)), 'FontSize', 10)
plot(tk(2), A(2), 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
text(tk(2) + 1, A(2) + 0.05, sprintf('(t=%.2f, y=%.3f)', tk(2), A(2)), 'FontSize', 10)
plot(tk(3), A(3), 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
text(tk(3) + 1, A(3) + 0.05, sprintf('(t=%.2f, y=%.3f)', tk(3), A(3)), 'FontSize', 10)
legend('Data','aproximation','Location','best')

%vypocet polov
polyG=pole(G)       %roots([T0^2 2*b*T0 1])

omegav=abs(imag(polyG(1)))
alpha=abs(real(polyG(1)))
omegan=sqrt(omegav^2+alpha^2)

%z prenosovej f.
omegan1=1/T0
[omegan omegan1]

%z periody kmitov
Tk=tk(3)-tk(1);
omegav_T=(2*pi)/Tk

[omegav omegav_T]
