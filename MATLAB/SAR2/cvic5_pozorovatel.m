clear, close all, clc
cit = 3
men = conv([1 1 0],[2 1])

citn = cit/men(1) %citatel novy
menn = men/men(1) %menovatel novy

A = [0 1 0 ; 0 0 1 ; -menn(end) -menn(end-1) -menn(end-2)]'
c = [0 ; 0 ; 1]
b = [citn 0 0]'
d = 0

% a) uloha zistit pozorovatelnost
Qp = [c'; c'*A; c'*A^2]
rankQp = rank(Qp)
det(Qp)

% b) simulacia normanej formu pozorovatela
a0 = menn(end), a1 = menn(end-1), a2 = menn(end-2)
b0 = citn, b1 = 0, b2 = 0;
p0=0; p1=0; p2=0;
Tstep=1;
PocP=0;
sim('NFP.slx',13)


figure  
plot(tout, yp,'-', tout, y,'--','LineWidth',2)
grid on
xlabel('cas[c]')
ylabel('y[t]')
title('ORO: prechodova.ch')
legend('NFP', 'G(s','Location','Best')

% c) navrh pozorovatela
lambda=[-1 -1 -1]
Pw = conv(conv([1 -lambda(1)], [1 -lambda(2)]), [1 -lambda(3)])
alfa0 = Pw(end), alfa1 = Pw(end-1), alfa2 = Pw(end-2)
p0 = alfa0 - a0
p1 = alfa1 - a1
p2 = alfa2 - a2
L = [p0 p1 p2]

% d) simulacia systemu s pozorovatelom
Tstep=10;
PocP=1;
sim('NFP.slx',13)

y1=y,u1=u, yp1=yp, tout1=tout;

lambda=[-1 -2 -5]
Pw = conv(conv([1 -lambda(1)], [1 -lambda(2)]), [1 -lambda(3)])
alfa0 = Pw(end), alfa1 = Pw(end-1), alfa2 = Pw(end-2)
p0 = alfa0 - a0
p1 = alfa1 - a1
p2 = alfa2 - a2
L = [p0 p1 p2]

sim('NFP.slx',13)
yp2=yp, tout2=tout;


lambda=[-5 -5 -5]
Pw = conv(conv([1 -lambda(1)], [1 -lambda(2)]), [1 -lambda(3)])
alfa0 = Pw(end), alfa1 = Pw(end-1), alfa2 = Pw(end-2)
p0 = alfa0 - a0
p1 = alfa1 - a1
p2 = alfa2 - a2
L = [p0 p1 p2]

sim('NFP.slx',13)
yp3=yp, tout3=tout;


figure 
plot(tout1, yp1,tout2, yp2,tout3, yp3,'LineWidth',2)
hold on
plot(tout, y,'--','LineWidth',2)
plot(tout, u,':','LineWidth',2)
grid on
xlabel('cas[c]')
ylabel('y[t]')
title('Pozorovatel stavu')
legend('-1 -1 -1','-1 -2 -5','-5 -5 -5', 'G(s','u(s)','Location','Best')

%% d) simulacia pomocou A, b, c, d
lambda=[-1 -1 -1]
Pw = conv(conv([1 -lambda(1)], [1 -lambda(2)]), [1 -lambda(3)])
alfa0 = Pw(end), alfa1 = Pw(end-1), alfa2 = Pw(end-2)
p0 = alfa0 - a0
p1 = alfa1 - a1
p2 = alfa2 - a2




Ap=A; Bp=b; Cp=c';              % Cp musi byt riadok 1x3 (c je stlpec)
L=[p0;p1;p2]
size(Ap), size(Bp), size(Cp), size(L)   % [3 3] [3 1] [1 3] [3 1]
La=acker(Ap',Cp',lambda)        % Cp' je stlpec, La = L' (riadok 1x3)
eig(Ap-L*Cp)                    % musi vyjst -1 -1 -1


tout=13;
sim('NFP_d.slx',tout)
figure
plot(tout,y,tout,y1,'--','LineWidth',2)
grid on
xlabel('cas [s]'), ylabel('y(t)')
legend('y (sustava)','y1 (odhad)','Location','best')

% c)




%% uloha 2

clear, close all, clc
k=100, b=4, m=1
A=[0 1; -k/m -b/m]'
C=[0; 1/m]
B=[1; 0]
D=0

cit=[1];
men=[1 4 100];

[cit, men]=ss2tf(A, B, C', D)

Qp = [C'; C'*A]
rankQp = rank(Qp)
det(Qp)    %det je -1 cize system je pozorovatelny


% b) simulacia normanej formu pozorovatela
a0 = men(end), a1 = men(end-1);
b0 = cit(end), b1 = 0;
p0=0; p1=0;
Tstep=1;
PocP=0;
x0=[0 ;5];
sim('NFP_2.slx',13)

figure
plot(tout, yp,'-', tout, y,'--','LineWidth',2)
grid on
xlabel('cas[c]')
ylabel('y[t]')
title('ORO: prechodova.ch')
legend('NFP', 'G(s','Location','Best')

%c) navrh pozorovatela
lambda=[-1 -1]
Pw = conv([1 -lambda(1)], [1 -lambda(2)])
alfa0 = Pw(end), alfa1 = Pw(end-1),
p0 = alfa0 - a0
p1 = alfa1 - a1
L = [p0 p1]

Tstep=10;
PocP=1;
sim('NFP_2.slx',13)
yp1=yp, tout1=tout;


lambda=[-10 -10]
Pw = conv([1 -lambda(1)], [1 -lambda(2)])
alfa0 = Pw(end), alfa1 = Pw(end-1),
p0 = alfa0 - a0
p1 = alfa1 - a1
L = [p0 p1]

Tstep=10;
PocP=1;
sim('NFP_2.slx',13)
yp2=yp, tout2=tout;


lambda=[-30 -30]
Pw = conv([1 -lambda(1)], [1 -lambda(2)])
alfa0 = Pw(end), alfa1 = Pw(end-1),
p0 = alfa0 - a0
p1 = alfa1 - a1
L = [p0 p1]

Tstep=10;
PocP=1;
sim('NFP_2.slx',13)
yp3=yp, tout3=tout;


figure
plot(tout1, yp1, tout2,yp2, tout3, yp3,'LineWidth',2); hold on;
plot(tout, y,'--','LineWidth',2); hold on;
plot(tout, u/100,':','LineWidth',2); hold on;
grid on
xlabel('cas[c]')
ylabel('y[t]')
title('Pozorovatel stavu')
legend('-1 -1','-10 -10','-30 -30', 'G(s','u(s)','Location','Best')