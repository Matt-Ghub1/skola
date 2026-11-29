close all 
clc

WS=load('QueryWheelSpeed.txt');
B=1.32;     %rozchod v metroch
z=161;      %zaciatok
k=483;      %koniec
b=B/2;

cas= WS(z:k,1)*0.001;
LP=WS(z:k,2)/50/3.6;
PP=WS(z:k,3)/50/3.6;
LZ=WS(z:k,4)/50/3.6;    %v1
PZ=WS(z:k,5)/50/3.6;    %v2

figure
subplot(2,2,1)
hold on;
plot(cas,LP);plot(cas,PP);plot(cas,LZ);plot(cas,PZ);
xlabel('cas[s]');ylabel('m/s');legend('LP','PP','LZ','PZ');grid on;

% Zatacanie naprav, orientacia a poloha vozidla
b=B/2;


RZ=((PZ+LZ)./(PZ-LZ)).*b;
RP=((PP+LP)./(PP-LP)).*b;

subplot(2,2,2)
plot(cas,RZ,cas,RP)
xlabel('cas[s]');ylabel('polomer zatacania [m]');
legend('zadna naprava','predna naprava');
grid on;

% časový priebeh orientácie vozidla psí


v_t=(PZ+LZ)/2;
w_t=(PZ-LZ)/B;
dt=[0;diff(cas)];
fnct=w_t.*dt;
psi_t=cumsum(fnct);

subplot(2,2,3)
plot(cas,psi_t)
xlabel('cas[s]');ylabel('orientácia psi');legend('orientácia v rad');grid on;

% priebeh polohy vozidla(X,Y)

fnctx=v_t.*dt.*cos(psi_t);   
fncty=v_t.*dt.*sin(psi_t);   
X_t=cumsum(fnctx);
Y_t=cumsum(fncty);


subplot(2,2,4)
plot(X_t,Y_t)
xlabel('poloha X');ylabel('poloha Y');legend('poloha vozidla');grid on;



