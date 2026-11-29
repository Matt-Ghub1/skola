clear; close all; clc;

men = [1 3/2 1/2 0];
cit = 3/2;


A = [0 1 0; 0 0 1; 0 -0.5 -1.5];
B = [0; 0; 1];
C = [1.5; 0; 0];
D = 0;

Qr = [B A*B (A^2)*B];

display('Rank: ')
rank(Qr)
display('Determinant: ')
det(Qr)

a = [men(end) men(end-1) men(end-2)]
b = [cit 0 0]

sim('NFR.slx',11)
figure
plot(tout,y,'LineWidth',2)
xlabel('cas')
ylabel('y(t)')
title('ORO - prechodova ch.')

%% c) navrh stavoveho regulatora
lambda1 = [-1 -1 -1]
Pw1=conv(conv([1 -lambda1(1)],[1 -lambda1(2)]),[1 -lambda1(3)])
alfa1 = [Pw1(end) Pw1(end-1) Pw1(end-2)]
r= alfa1-a

Auro=A-B.*r
eig(Auro)

f0=alfa1(1)/b(1);
sim('NFRsch_stavovR.slx',11)
figure
subplot(2,1,1)
plot(tout,y,'LineWidth',2)
hold on
plot(tout,w,'m:','LineWidth',2)
xlabel('cas')
ylabel('y(t)')
title('Stavove riadenie')
legend('-1 -1 -1','w','Location','Best')
grid on

subplot(2,1,2)
plot(tout,u,'LineWidth',2)
xlabel('cas')
ylabel('u(t)')
title('Riadiaci zasah')



lambda2 = [-1 -2 -5]
Pw2=conv(conv([1 -lambda2(1)],[1 -lambda2(2)]),[1 -lambda2(3)])
alfa2 = [Pw2(end) Pw2(end-1) Pw2(end-2)]
r= alfa2-a

Auro=A-B.*r
eig(Auro)

f1=alfa1(1)/b(1);
sim('NFRsch_stavovR.slx',11)




lambda3 = [-5 -5 -5]
Pw3=conv(conv([1 -lambda3(1)],[1 -lambda3(2)]),[1 -lambda3(3)])
alfa3 = [Pw3(end) Pw3(end-1) Pw3(end-2)]
r= alfa3-a

Auro=A-B.*r
eig(Auro)

f0=alfa3(1)/b(1);
sim('NFRsch_stavovR.slx',11)