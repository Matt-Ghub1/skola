clear
close all
clc

x=[0 0.21 4.17 6.26 8.34 10.43 12.52 14.6 16.69 18.77 20.86 22.95 25.03 27.12 29.2 31.29 33.37 35.46 37.55 39.63 41.72 45.89]';
y=[0 27 97 152 186 220 235 256 275 285 305 311 318 327 333.5 335 337 338 341.5 342 343 343]'; %otáčky 
save data_Zadanie1 x y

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

%/////////////////////////////Kvadraticka predurcena////////////////////////////////////////////
A3=[x x.^2];
B3=y;
X3 = A3\B3;

b31 = X3(1); b32 = X3(2);

y3a = b31*x + b32*x.^2;
E3 = sum((y - y3a).^2);
Kd3 = 1 - E3/sum((y - mean(y)).^2);

%/////////////////////////////Logisticka krivka////////////////////////////////////////////
p1=1/y(end);    %posledna hodnota z grafu
p0=1/10000;           %odcitam z grafu pre x = 0
p2=1/y0-p1;
p3=-0.5;           %p(3) volim mensie ako 0

P0=[p1 p2 p3];
Popt=lsqcurvefit(@logisticka_funkcia,P0,x,y);
[P0; Popt];

ya0=logisticka_funkcia(P0,x);
yaopt=logisticka_funkcia(Popt,x);

E4 = sum((y - yaopt).^2);
Kd4 = 1 - E4/sum((y - mean(y)).^2);
            



%//////////////////Menu///////////////////////////////

a=10;
while a>1       %opakuj pokial podmienka plati
    vyber=menu('Vyber aproximacie','Kvadraticka','Kubicka','Kvadraticka predurcena','Logisticka krivka','porovnanie','Koniec');
    switch vyber
        case(1)
            disp('---------------------------------------')
            disp('Kvadraticka aproximacia: y=b0+b1*x+b2*x^2')
            disp('E=')
            disp(E1)
            disp('Kd=')
            disp(Kd1)

            plot(x,y,'black*','LineWidth',1)
            hold on
            grid on
            plot(x,y1a,'gx-','LineWidth',1.5)
            xlabel('hltnosť turbíny')
            ylabel('počet otáčok')
            legend('Data','Kvadraticka aproximacia','Location','best')
            hold off

        case(2)
            disp('---------------------------------------')
            disp('Kubicka aproximacia: y=b0+ b1*x + b2*x^2 + b3*x^3')
            E2
            Kd2

            plot(x,y,'black*','LineWidth',1)
            hold on
            grid on
            plot(x,y2a,'rx-','LineWidth',1.5)
            xlabel('hltnosť turbíny')
            ylabel('počet otáčok')
            legend('Data','Kubicka aproximacia','Location','best')
            hold off

        case(3)
            disp('---------------------------------------')
            disp('Kvadraticka aproximacia predurcena: y=b1*x+b2*x^2')
            E3
            Kd3

            plot(x,y,'black*','LineWidth',1)
            hold on
            grid on
            plot(x,y3a,'bx-','LineWidth',1.5)
            xlabel('hltnosť turbíny')
            ylabel('počet otáčok')
            legend('Dáta','predurčená Kvadratická aprox.','Location','best')
            hold off

        case(4)
            disp('-------------------------------------------------')
            disp('Logisticka krivka') 
            E4
            Kd4

            plot(x,y,'black*','LineWidth',1)
            hold on
            plot(x,yaopt,'mx-','LineWidth',1.5)
            legend('Data','Logisticka krivka','Location','best')
            grid on
            xlabel('hltnosť turbíny')
            ylabel('počet otáčok')
            legend('Dáta','Logisticka krivka','Location','best')
            hold off
        case(5)
            plot(x,y1a,'gx-','LineWidth',1.5)    %kvadriaticka aproximacia
            hold on
            plot(x,y2a,'rx-','LineWidth',1.5)
            plot(x,y3a,'bx-','LineWidth',1.5)
            plot(x,yaopt,'mx-','LineWidth',1.5)
            plot(x,y,'black*','LineWidth',2)
            legend('kvadraticka','kubicka','kvadraticka predurcena','logisticka krivka','Data','Location','best')
            grid on
            xlabel('hltnosť turbíny')
            ylabel('počet otáčok')

            funkcie={'kvadraticka';'kubicka';'kvadraticka predurcena';'logisticka krivka'};
            hold off
            Ecka=[E1;E2;E3;E4];
            kdcka=[Kd1;Kd2;Kd3;Kd4];

            T5=table(funkcie,Ecka,kdcka);


        case(6)
            disp('Koniec')
            a=0;
    end
end