load("data_Zadanie1.mat")

%//////////////////////////Kvadraticka///////////////////////////////////////////////
n=length(x);
A1=[n sum(x) sum(x.^2);
    sum(x) sum(x.^2) sum(x.^3);
    sum(x.^2) sum(x.^3) sum(x.^4)];
B1=[sum(y) ;sum(y.*x) ;sum(y.*(x.^2))];
X1=A1\B1;

b10=X1(1); b11=X1(2); b12=X1(3);

y1a= b10 + b11*x + b12*x.^2;
E1=sum((y-y1a).^2);
Kd1=1-E1/sum((y-mean(y)).^2);

%/////////////////////////////Kubicka////////////////////////////////////////////
A2=[n sum(x) sum(x.^2) sum(x.^3);
    sum(x) sum(x.^2) sum(x.^3) sum(x.^4);
    sum(x.^2) sum(x.^3) sum(x.^4) sum(x.^5);
    sum(x.^3) sum(x.^4) sum(x.^5) sum(x.^6)];

B2=[sum(y) ;sum(y.*x) ;sum(y.*(x.^2)) ;sum(y.*(x.^3))];
X2=A2\B2;

b20=X2(1); b21=X2(2); b22=X2(3); b23=X2(4);

y2a = b20 + b21*x + b22*x.^2 + b23*x.^3;
E2=sum((y-y2a).^2);
Kd2=1-E2/sum((y-mean(y)).^2);

%/////////////////////////////Kvadraticka predurcena//////////////////////////////
A3=[x x.^2];
B3=y;
X3 = A3\B3;

b31 = X3(1); b32 = X3(2);

y3a = b31*x + b32*x.^2;
E3 = sum((y - y3a).^2);
Kd3 = 1 - E3/sum((y - mean(y)).^2);

%/////////////////////////////Logisticka krivka////////////////////////////////////

p1=1/y(end);    %posledna hodnota z grafu
y0=1/10000;           %odcitam z grafu pre x = 0
p2=1/y0-p1;
p3=-0.5;           %p(3) volim mensie ako 0

P0=[p1 p2 p3];
Popt=lsqcurvefit(@logisticka_funkcia,P0,x,y);
[P0; Popt];

ya0=logisticka_funkcia(P0,x);
yaopt=logisticka_funkcia(Popt,x);

E4 = sum((y - yaopt).^2);
Kd4 = 1 - E4/sum((y - mean(y)).^2);

%////////////////////////////////////////////////////
save data_Zadanie1.mat
disp('Parametre vypocitane')
Modul3              %zapni Modul3