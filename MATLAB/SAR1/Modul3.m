load data_Zadanie1.mat

%//////////////////Menu///////////////////////////////

a=10;
while a>1
    vyber=menu('Vyber aproximacie','Kvadraticka','Kubicka','Kvadraticka predurcena','Logisticka krivka','porovnanie','Koniec');
    if vyber==0             %program sa zatvori aj ked dam X na okne Menu
        break
    end
    switch vyber
        case(1)
            disp('---------------------------------------')
            disp('Kvadraticka aproximacia: y=b0+b1*x+b2*x^2')
            fprintf('E = %.4f  |  Kd = %.4f\n', E1, Kd1)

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
            fprintf('E = %.4f  |  Kd = %.4f\n', E2, Kd2)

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
            fprintf('E = %.4f  |  Kd = %.4f\n', E3, Kd3)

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
            fprintf('E = %.4f  |  Kd = %.4f\n', E4, Kd4)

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
            plot(x,y1a,'gx-','LineWidth',1.5)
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
            close all force             %zatvori aj okno s grafmi
            a=0;
    end
end