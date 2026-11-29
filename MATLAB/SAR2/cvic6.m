clear, close all, clc

S1=2.025e-3;   %plocha prierezu nadrze vm2
S2= S1;

alfa1=2.08*10^-5;
alfa2=1.63*10^-5;

Qmax=1.4e-5;

h2p=0.1  %zvolime PB v m

q1p=alfa2*sqrt(h2p)
h1p=h2p+h2p*(alfa2/alfa1)^2
PB=[q1p, h1p, h2p] %cely PB

beta1=alfa1/S1
beta2=alfa1/S2
beta3=alfa2/S2

gama1= beta1/(2*sqrt(h1p-h2p))
gama2= beta2/(2*sqrt(h1p-h2p))
gama3= beta3/(2*sqrt(h2p))


A=[-gama1 gama1; gama2 -gama2-gama3]
B=[1/S1 ; 0]
C=[0 ; 1]
D=0

disp('Zosilnenie:')
gain_nadrz=dcgain(ss(A,B,C',D))

t=1500;

% sim("cvic6_sim.slx",t)


steptime=1500;  %cas skoku z PB
Tsim=4000;
final_value=0.02
sim('cvic6_sim.slx',Tsim)
figure
subplot(2,1,1)
plot(h2_nelin.Time,h2_nelin.Data*100,'r',h2_lin.Time,h2_lin.Data*100,'b'); grid on; hold on;
xlabel('cas')
ylabel('vyska hladiny')
legend('nelinearny system','linearizovany system','Location','Best')
title('priebeh cely experiment')

subplot(2,1,2)
plot(h2_nelin.Time,h2_nelin.Data*100,'r',h2_lin.Time,h2_lin.Data*100,'b'); grid on; hold on;
axis([1450 3000 9.95 10.5])
xlabel('cas')
ylabel('vyska hladiny')
title('detail experimentu')
legend('nelinearny system','linearizovany system','Location','Best')



