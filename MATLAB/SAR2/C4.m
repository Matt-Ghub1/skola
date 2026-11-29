clear, close all, clc
cit = 3
men = conv([1 1 0],[2 1])

citn = cit/men(1) %citatel novy
menn = men/men(1) %menovatel novy

A = [0 1 0 ; 0 0 1 ; -menn(end) -menn(end-1) -menn(end-2)]
b = [0 ; 0 ; 1]
c = [citn 0 0]
d = 0


% a) uloha zistit riaditelnost
Qr = [b A*b A^2*b]

rankQr = rank(Qr)
det(Qr)

% b) ORO - schema v NFR
a0 = menn(end), a1 = menn(end-1), a2 = menn(end-2)
b0 = citn, b1 = 0, b2 = 0

sim("NFR.slx",11)
figure
plot(tout,y,LineWidth=2)
xlabel('cas')
ylabel('y(t)')
title('ORO - prechodova charaktreristika')
%vyzera to tak ako to vyzera lebo v menovateli je ten integrator s, ten
%sposobuje ze to ide prec do hora a neskonci to na 3?

%% c) navrh stavoveho regulatora
lambda = [-1 -1 -1]
Pw = conv(conv([1 -lambda(1)], [1 -lambda(2)]), [1 -lambda(3)])
alfa0 = Pw(end), alfa1 = Pw(end-1), alfa2 = Pw(end-2)
r0 = alfa0 - a0
r1 = alfa1 - a1
r2 = alfa2 - a2
K = [r0 r1 r2]
Auro = A - b*K
eig(Auro)

f0 = alfa0/b0

sim('NFRsch_stavovR.slx', 11)
y1=y,u1=u, w1=w, tout1=tout;
% toto bol navrh 1. regulatora


lambda = [-1 -2 -5]
Pw = conv(conv([1 -lambda(1)], [1 -lambda(2)]), [1 -lambda(3)])
alfa0 = Pw(end), alfa1 = Pw(end-1), alfa2 = Pw(end-2)
r0 = alfa0 - a0
r1 = alfa1 - a1
r2 = alfa2 - a2
K = [r0 r1 r2]
Auro = A - b*K
eig(Auro)

f0 = alfa0/b0

sim('NFRsch_stavovR.slx', 11)
y2=y,u2=u, w2=w, tout2=tout;
% toto bol navrh 2. regulatora


lambda = [-5 -5 -5]
Pw = conv(conv([1 -lambda(1)], [1 -lambda(2)]), [1 -lambda(3)])
alfa0 = Pw(end), alfa1 = Pw(end-1), alfa2 = Pw(end-2)
r0 = alfa0 - a0
r1 = alfa1 - a1
r2 = alfa2 - a2
K = [r0 r1 r2]
Auro = A - b*K
eig(Auro)

f0 = alfa0/b0

sim('NFRsch_stavovR.slx', 11)
y3=y,u3=u, w3=w, tout3=tout;
% toto bol navrh 3. regulatora

figure
subplot(2,1,1)
plot(tout1,y1,tout2,y2,tout3,y3,'LineWidth',2)
hold on
plot(tout,w,'m:','LineWidth',2)
legend('-1 -1 -1','-1 -2 -5','-5 -5 -5','w', 'Location','best')
xlabel('cas')
ylabel('y(t)')
title('Stavovy riadenie')
grid on

subplot(2,1,2)
plot(tout1,u1,'-','LineWidth',3) 
hold on
plot(tout2,u2,'--','LineWidth',3)
plot(tout3,u3,':','LineWidth',2)
legend('-1 -1 -1','-1 -2 -5','-5 -5 -5', 'Location','best')
xlabel('cas')
ylabel('u(t)')
title('Riadiaci zasah')
grid on