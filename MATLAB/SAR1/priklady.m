clc, close all

u=[2 3 4 5 6 8 9 10];
y=[2.78 5.50 9.12 13.6 18.5 32.5 40.5 49.5];
plot(u,y)
%%
u=u(2:6);
y=y(2:6);
yapr=b3*u^3+b1*u;

E = sum((y - yapr).^2)
Kd = 1 - E/sum((y - mean(y)).^2)

figure
plot(u,y)
hold on
plot(u,yapr)
grid on

n=length(u);
A1=[n sum(u) sum(u.^2);
    sum(u) sum(u.^2) sum(u.^3);
    sum(u.^2) sum(u.^3) sum(u.^4)];
B1=[sum(y) ;sum(y.*u) ;sum(y.*(u.^2))];
X1=A1\B1;

b10=X1(1); b11=X1(2); b12=X1(3);

y1a= b10 + b11*u + b12*u.^2;
E1=sum((y-y1a).^2)
Kd1=1-E1/sum((y-mean(y)).^2)

figure
plot(u,y1a)
hold on
plot(u,y)
grid on
%%
K=1.5; alfa=1; wd=1.5;
w0=sqrt(alfa^2 + wd^2);
xi= alfa/w0;
G=tf(K*w0^2,[1,2*alfa,w0^2])
step(G); grid on;

%%
Gp=tf(2,[1 2.5 1])
Gr=tf([0.6 0.6],[1 0])
% Gr=pid(0.6,0.6,0)
Guro=feedback(Gp*Gr,1)
pole(Guro)
Gew=feedback(1,Gp*Gr)
guw=feedback(Gr,Gp)


step(Guro)
grid on
stepinfo(Guro,"SettlingTimeThreshold",0.05)


%%
Gp=tf(2,[1 (4/2.5) 1])
% Gr=tf([0.6 0.6],[1 0]);
% Gr=pid(0.6,0.6,0)
% Guro=feedback(Gp*Gr,1);
pole(Gp)
nyquist(Gp)
