x=[-30 -20 -10 0 10 15 20 30 40 50 60]' ;
y=[0 0 0.02 0.15 0.5 0.73 0.85 0.95 0.98 1 1]';

plot(x,y,'b-o','LineWidth',2)
xlabel('x')
ylabel('y')
title("logisticka aproximacia")

p1=1/y(end);       %posledna hodnota z grafu
y0=0.15;           %odcitam z grafu pre x = 0
p2=1/y0-p1;
p3=-0.1;           %p(3) volim mensie ako 0

P0=[p1 p2 p3];
Popt=lsqcurvefit(@logisticka_funkcia,P0,x,y)
[P0; Popt]

ya0=logisticka_funkcia(P0,x);
yaopt=logisticka_funkcia(Popt,x);
hold on
plot(x,ya0,'g-','LineWidth',2)
plot(x,yaopt,'m-','LineWidth',2)
legend('Data','P0','Logisticka.f','Location','best')
