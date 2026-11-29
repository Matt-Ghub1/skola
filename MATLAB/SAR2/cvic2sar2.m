%% 2. priklad tlmic
clear, close all, clc
k=100, bb=4, m=1
A=[0 1; -k/m -bb/m]
b=[0; 1/m]
c=[1; 0]
d=0
tskok = 5;
uskok = 200;
inic = [5;0];
sim('cvic1sar2sim.slx',10)


figure
subplot(3,1,1)
plot(tout,y,'LineWidth',2)
xlabel('cas')
ylabel('y(t)')
title('prechodova charakteristika')

subplot(3,1,2)
plot(tout,x,'LineWidth',2)
xlabel('cas')
ylabel('x(t)')
legend('x_1=i_L','x_2=u_C','Location','Best')
title('stavove veliciny')

subplot(3,1,3)
plot(tout,u,'LineWidth',2)
xlabel('cas')
ylabel('u(t)')
title('Akcny zasah')
grid on


%% druhe cviko
%a) charakteristicka matica
syms s
charMat=s*eye(2)-A

%b)  vlastne cisla matice a
eig(A)

%c) rezolventa: FI(s)=(sI-A)^(-1)
rezolventa=inv(charMat)

%d) fundamentalna matica FI(t)=e^(At)
FUNDAMENTALNA_M=ilaplace(rezolventa)

%e) prenososva funkcia
Gs=c'*rezolventa*b + d

%f) korene prenosovej funkcie
korene=roots([1 4 100])

%g) odozva systemu y(t)
Ys=c'*rezolventa*[5;0]+c'*rezolventa*b*200/s*exp(-5*s)
yt=vpa(ilaplace(Ys),4)

tm=0:0.01:10;
ym=5.0*exp(-2.0*tm).*(cos(9.798*tm) - 0.2041*sin(9.798*tm)) + 2.041*exp(-2.0*tm).*sin(9.798*tm) - 200.0*heaviside(1.0*tm - 5.0).*(0.01*exp(10.0 - 2.0*tm).*(cos(9.798*tm - 48.99) + 0.2041*sin(9.798*tm - 48.99)) - 0.01)

figure
plot(tm,ym,'LineWidth',2)
xlabel('cas')
ylabel('y(t)')
title('Priebeh y(t) - Laplace')
grid

hold on 
plot(tout,y,'m--','LineWidth',2)
legend('Laplace','Simulink','Location','Best')

%% druhy priklad 2.cvicenia RLC obvod
clear, close all, clc

R=100, L=0.05, C=0.00002
A=[-R/L -1/L; 1/C 0]
b=[1/L; 0]
c=[-R; -1]
d=1

tskok = 0;
uskok = 1;
inic = 0;
sim('cvic1sar2sim.slx',0.015)

figure
subplot(3,1,1)
plot(tout,y,'LineWidth',2)
xlabel('cas')
ylabel('y(t)=u_L(t)')
title('prechodova charakteristika')

subplot(3,1,2)
plot(tout,x,'LineWidth',2)
xlabel('cas')
ylabel('x(t)')
legend('x_1=i_L','x_2=u_C','Location','Best')
title('stavove veliciny')

subplot(3,1,3)
plot(tout,x,'LineWidth',2)
xlabel('cas')
ylabel('u(t)')
title('Akcny zasah')
grid on

%% 
syms s
% a) charakteristicka matica
charMAT=s*eye(2)-A
% b) vlastne cisla
vl_cisla=eig(A)
%c) rezolventa
rezolventa=inv(charMAT)
%d) fundamentalna matica e^(At)
FUNDAMENTALNA_M=ilaplace(rezolventa)
%e) prenosova funkcia
Gs=simplify(c'*rezolventa*b+d)

%f) korene
korene=roots([1 2000 1000000])

%g) odozva systemu y(t)
YS=(c'*rezolventa*b+d)*1/s
yt=vpa(ilaplace(YS),4)

tm=0:0.0001:0.015;
ym=exp(-1000.0*tm) - 1000.0*tm.*exp(-1000.0*tm)

figure
plot(tm,ym,'LineWidth',2)
xlabel('cas')
ylabel('y(t)')
title('Priebeh y(t) - Laplace')
grid on
hold on
plot(tout,y,'m--','LineWidth',2)
legend('Laplace','Simulink','Location','Best')

%% 3.uloha
Aj= [-1.5 0 0; 0 -1 1; 0 0 -1]
bj=[1; 0; 1];
cj=[1.5; 2; -1];
dj=0;

syms s

Gs=cj'*inv(s*eye(size(Aj))-Aj) * bj