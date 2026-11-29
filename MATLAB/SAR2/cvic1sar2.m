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