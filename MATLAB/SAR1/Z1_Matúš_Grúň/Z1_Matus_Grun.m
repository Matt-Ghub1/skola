clear; close all; clc;
v=50;

while v>1
    vyber1=menu('Vyber dáta','Zadaj Vlastné a ulož','Načítaj Uložené v súbore','Použi moje Dáta','Koniec');
    if vyber1==0             %program sa zatvori aj ked dam X na okne Menu
        return
    end
    switch vyber1
        case(1)
            % Pýtaj dáta a ulož ich
            x = input('Zadajte hodnoty x ako vektor (napr. [0 1 2]): ');
            y = input('Zadajte hodnoty y ako vektor (napr. [0 1 2]): ');
            save data_Zadanie1.mat x y
            v=0;
        case(2)
            % nacitaj dáta zo súboru
            load('data_Zadanie1.mat');
            v=0;
        case(3)
            x=[0 0.21 4.17 6.26 8.34 10.43 12.52 14.6 16.69 18.77 20.86 22.95 25.03 27.12 29.2 31.29 33.37 35.46 37.55 39.63 41.72 45.89];
            y=[0 27 97 152 186 220 235 256 275 285 305 311 318 327 333.5 335 337 338 341.5 342 343 343];
            v=0;
        case(4)
            disp('Koniec')
            close all force
            return
    end
end


vyber2=menu('Chceš použiť vlastné hodnoty p2 a p3?','Áno','Nie');
if vyber2 == 1
    p2 = input('Zadajte hodnotu premennej p2: ');
    p3 = input('Zadajte vlastné hodnoty p3 (pozor p3<0):  ');
end

% x=[0 0.21 4.17 6.26 8.34 10.43 12.52 14.6 16.69 18.77 20.86 22.95 25.03 27.12 29.2 31.29 33.37 35.46 37.55 39.63 41.72 45.89];
% y=[0 27 97 152 186 220 235 256 275 285 305 311 318 327 333.5 335 337 338 341.5 342 343 343]; %otáčky

x = x';
y = y';
disp('data ulozene')

%//////////Modul2/////////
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

p1=1/y(end)
if vyber2 ~= 1
    y0=y(x==0);     %odcitam z grafu pre x = 0
    if y0==0
        y0=1/10000  % ak je y0= 0 tak daj male cislo lebo nulou sa neda delit
    end
    p2=1/y0-p1
    p3=-0.5;
end

P0=[p1 p2 p3];
Popt=lsqcurvefit(@logisticka_funkcia,P0,x,y);
[P0; Popt];

ya0=logisticka_funkcia(P0,x);
yaopt=logisticka_funkcia(Popt,x);

E4 = sum((y - yaopt).^2);
Kd4 = 1 - E4/sum((y - mean(y)).^2);


a=1;
while a==1
    vyber3=menu('Vyber aproximacie','Kvadraticka','Kubicka','Kvadraticka preurcena','Logisticka krivka','porovnanie v tabulke','Graficke zobrazenie','Koniec');
    if vyber3==0             %program sa zatvori aj ked dam X na okne Menu
        break
    end
    switch vyber3
        case(1)
            disp('---------------------------------------')
            disp('Kvadraticka aproximacia: y=b0+b1*x+b2*x^2')
            fprintf('E = %.4f  |  Kd = %.4f\n', E1, Kd1)
            fprintf('y = (%.4f)*x^2 + (%.4f)*x + (%.4f)\n', b12, b11, b10);


        case(2)
            disp('---------------------------------------')
            disp('Kubicka aproximacia: y=b0+ b1*x + b2*x^2 + b3*x^3')
            fprintf('E = %.4f  |  Kd = %.4f\n', E2, Kd2)
            fprintf('y = (%.4f)*x^3 (%.4f)*x^2 + (%.4f)*x + (%.4f)\n',b23 ,b22, b21, b20);

        case(3)
            disp('---------------------------------------')
            disp('Kvadraticka aproximacia preurcena: y=b1*x+b2*x^2')
            fprintf('E = %.4f  |  Kd = %.4f\n', E3, Kd3)
            fprintf('y = (%.4f)*x^2 + (%.4f)*x\n', b32, b31);

        case(4)
            disp('-------------------------------------------------')
            disp('Logisticka krivka')
            fprintf('E = %.4f  |  Kd = %.4f\n', E4, Kd4)
            fprintf('y = 1 / ((%.4f) + (%.4f)*exp((%.4f)*x))\n', Popt(1), Popt(2), Popt(3));

        case(5)
            funkcie={'kvadraticka';'kubicka';'kvadraticka preurcena';'logisticka krivka'};
            Ecka=[E1;E2;E3;E4];
            kdcka=[Kd1;Kd2;Kd3;Kd4];

            konstanty = [Kd1, Kd2, Kd3, Kd4];
            idx = find(abs(konstanty - 1) == min(abs(konstanty - 1)));          %hlada index Kdcka s najblizsou hodnotou k 1
            nazvy={'Kvadraticka','Kubicka','preurcena kvadraticka','Kubicka'};


            tabulka_vysledkov = table(funkcie,Ecka,kdcka)
            fprintf('najblizsie aproximuje %s',nazvy{idx});

            %//////////////////////Modul3/////////////////////////////////////////////////////////
        case(6)
            figure(1)
            plot(x,y,'black*','LineWidth',1)
            hold on
            grid on
            plot(x,y1a,'gx-','LineWidth',1.5)
            xlabel('hltnosť turbíny')
            title('Dáta + Kvadratická aproximácia')
            ylabel('počet otáčok')
            legend('Data','Kvadraticka aproximacia','Location','best')
            hold off

            figure(2)
            plot(x,y,'black*','LineWidth',1)
            hold on
            grid on
            plot(x,y2a,'rx-','LineWidth',1.5)
            title('Dáta + Kubická aproximácia')
            xlabel('hltnosť turbíny')
            ylabel('počet otáčok')
            legend('Data','Kubicka aproximacia','Location','best')
            hold off

            figure(3)
            plot(x,y,'black*','LineWidth',1)
            hold on
            grid on
            plot(x,y3a,'bx-','LineWidth',1.5)
            title('Dáta + preurčená Kvadratická aproximácia')
            xlabel('hltnosť turbíny')
            ylabel('počet otáčok')
            legend('Dáta','preurčená Kvadratická aprox.','Location','best')
            hold off

            figure(4)
            plot(x,y,'black*','LineWidth',1)
            hold on
            plot(x,yaopt,'mx-','LineWidth',1.5)
            legend('Data','Logisticka krivka','Location','best')
            grid on
            title('Dáta + Aproximácia logistickou krivkou')
            xlabel('hltnosť turbíny')
            ylabel('počet otáčok')
            legend('Dáta','Logisticka krivka','Location','best')
            hold off

            figure(5)
            plot(x,y1a,'gx-','LineWidth',1.5)
            hold on
            plot(x,y2a,'rx-','LineWidth',1.5)
            plot(x,y3a,'bx-','LineWidth',1.5)
            plot(x,yaopt,'mx-','LineWidth',1.5)
            plot(x,y,'black*','LineWidth',2)
            legend('kvadraticka','kubicka','kvadraticka preurcena','logisticka krivka','Data','Location','best')
            grid on
            title('Dáta + všetky aproximácie')
            xlabel('hltnosť turbíny')
            ylabel('počet otáčok')
            hold off

        case(7)
            disp('Koniec')
            close all force             %zatvori aj okno s grafmi
            a=0;
    end
end

% Vypracoval Matúš Grúň