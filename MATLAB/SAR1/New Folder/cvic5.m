clear, close all, clc

load udajeKmitavy.mat
plot(t,y,'bo-',LineWidth=2);
grid on

%[tk,A]=ginput

tk=[22.1774 39.1129 55.5645]
A=[186.2606 139.8017 151.9830]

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
T=tk(3)-tk(1);
omegav_T=(2*pi)/T

[omegav omegav_T]


%clear, close all
load udajeInt.mat
plot(t,y,'x-','LineWidth',2)
grid on
t0=4.3; y0=2.83; y1=2.07;
K=y1;     
A=y0/(K*t0)
n=2;            %hodnota z tabulky, podla toho co je A
Tp=t0/n
G=tf(K,conv(conv([1 0],[Tp 1]),[Tp 1]))
hold on 
step(G,20,'red')

K=1.85;             %toto tipujeme hodnoty K
G1=tf(K,conv(conv([1 0],[Tp 1]),[Tp 1]));
step(G1,20,'g') 

Tp=1.95             %toto tipujeme hodnoty Tp
G2=tf(K,conv(conv([1 0],[Tp 1]),[Tp 1]));
step(G2,20,'magenta')
legend('data','aproximacia1','aproximacia2','aproximacia3','Location','best')
