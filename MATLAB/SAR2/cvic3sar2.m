%mechanicky sustem z minuleho tyzdna
A=[0 1;-100 -4]
b=[0;1]
c=[1;0]
d=0
Gs=tf(1,[1 4 100])
[cit,men]=tfdata(Gs,'v')

%a) normalna forma riaditelnosti NFR
AR=[0 1; -men(end) -men(end-1)]
bR=[0;1]
cR=[cit(end); cit(end-1)]
dR=0
sys1R=ss(AR,bR,cR',dR)

%b) normalna forma pozorovatelnosti
AP=[0 -men(end); 1 -men(end-1)]
bP=[cit(end); cit(end-1)]
cP=[0;1]
dP=0
sys1P=ss(AP,bP,cP',dP)

%c) jourdanova forma
[r,p,k]=residue(cit, men)
Aj=[p(1) 0; 0 p(2)]
bj=[1; 1]
cj=[r(1); r(2)]
dj=0
sys1j=ss(Aj,bj,cj',dj)

%d) prepocet matic (A, b, c, d) na Gs a naopak
sys1P=ss(AP,bP,cP',dP)
[citR,menR]=tfdata(sys1R,'v')

[cit1,men1]=ss2tf(AP,bP,cP',dP)

%e) pomocou Matlabu tf2ss
[A1,b1,c1,d1]=tf2ss(citR,menR)

%% 2.uloha
cit2=[1 9 18]
men2=[2 9 13 6]
cit2v=cit2/men2(1)
men2v=men2/men2(1)

% a) normalna forma riaditelnosti
AR2=[0 1 0; 0 0 1; -men2v(end) -men2v(end-1) -men2v(end-2)]
bR2=[0; 0; 1]
cR2=[cit2v(end); cit2v(end-1); cit2v(end-2)]
dR2=0
sys2R=ss(AR2,bR2,cR2',dR2)

% b) NFP
AP2=[0 0 -men2v(end); 1 0 -men2v(end-1); 0 1 -men2v(end-2)]
bP2=[cit2v(end); cit2v(end-1); cit2v(end-2)]
cP2=[0;0;1]
dP2=0
sys2P=ss(AP2,bP2,cP2',dP2)

% c) Jordanova metoda
[r2,p2,k2]=residue(cit2v, men2v)
Aj2=diag(p2)
bj2=ones(length(p2),1)
cj2=r2
dj2=0
sys2j=ss(Aj2,bj2,cj2',dj2)

% d) charakteristicka matica
syms s 
charMatR=s*eye(size(AR2))-AR2
charMatJ=s*eye(size(Aj2))-Aj2

% e) vlastne cisla A 
vlcislaR=eig(AR2)
vlcislaP=eig(AP2)
vlcislaJ=eig(Aj2)

roots(men2)

%% 3. uloha

clear; close all; clc
% Definícia stavového opisu (2)
A = [-1.5   0   0; 0  -1   1; 0   0  -1];
B = [1; 0; 1];
C = [1.5  2  -1];
D = 0;

sys_ss = ss(A, B, C, D);

% 2. Výpočet prenosovej funkcie zo stavového opisu
[num, den] = ss2tf(A, B, C, D);
sys_tf = tf(num, den);

% Zobrazenie vypočítanej prenosovej funkcie v okne
disp('Prenosová funkcia G(s):');
tf(sys_tf)

% 3. Porovnanie prechodových charakteristík
figure;
step(sys_ss, 'b', sys_tf, 'r--');
grid on;
title('Porovnanie prechodových charakteristík');
xlabel('Čas t [s]');
ylabel('y(t)');
legend('Stavový opis (ss)', 'Prenosová funkcia (tf)');