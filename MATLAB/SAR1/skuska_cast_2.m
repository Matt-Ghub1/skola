clc, close all

u=[2 3 4 5 6 8 9 10]';
y=[2.78 5.50 9.12 13.6 18.5 32.5 40.5 49.5]';
plot(u,y)

u=u(2:6);
y=y(2:6);
disp('---------------------------------------')
disp('Predurcena Kubicka aproximacia: y=b3*u^3+b1*u;')
n=length(u);
A3p=[u.^1 u.^3];
B3p=y;

u3p=A3p\B3p;
b1p=u3p(1)
b3p=u3p(2)

y3pa=b3p*u.^3 + b1p*u.^1;
E3p=sum((y-y3pa).^2)
Kd3p=1-E3p/sum((y-mean(y)).^2)

hold on
plot(u,y3pa,'b--')

%%
T1=Tau1+Tau2;
Td=T1;
k1=4;
Tw=T1/1;
Ti=k1*Tw;
P=1/(K*Tw);
I=P/Ti;
D=P*Td;

PID_SIMC=pid(P,I,D)