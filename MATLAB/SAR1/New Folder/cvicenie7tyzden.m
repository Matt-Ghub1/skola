clear, close all
G1=tf(5,[0.5 1])
G2=tf(10,[1 0.5 3])

figure('Name','G1 - nyquist')
nyquist(G1);
grid on;

w05=0.5; Re05=4.7; Im05=-1.18; A05=sqrt(Re05^2 + Im05^2); fi05s=atan(Im05/Re05)*180/pi 
%omega, frequencia, odcitali sme hodnoty z grafu pre realne a imaginarne
%hodnoty, fi uz je rovno v stupnoch 
w5=5; Re5=0.695; Im5=-1.73; A5=sqrt(Re5^2 + Im5^2); fi5s=atan(Im5/Re5)*180/pi

figure('Name','G1 - bode')
bode(G1); grid on

A05db=20*log10(A05);A5db=20*log10(A5);

figure('Name','G2 - Nyquist')
nyquist(G2);
grid on

figure('Name','G2 - bode')
bode(G2);
grid on 

T0=sqrt(1/3)
b=0.5/(6*T0)
omv=sqrt(1-b^2)/T0
omrz=sqrt(1-2*b^2)/T0

