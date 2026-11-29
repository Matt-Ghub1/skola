clear
close all
clc

x=[0 0.3 0.8 1.1 1.6 2.3]';
y=[0.5 0.82 1.14 1.25 1.35 1.4]';

%plot(x,y,'o-')

disp('Linearna aproximacia: y=b0+b1*x')
n=length(x);
A1=[n sum(x);sum(x) sum(x.^2)];
B1=[sum(y);sum(y.*x)];
x1=A1\B1;
b0=x1(1);
b1=x1(2);

y1a=b1*x+b0;
E1=sum((y-y1a).^2)
Kd1=1-E1/sum((y-mean(y)).^2)

figure
plot(x,y,'o','LineWidth',2)

grid on
xlabel('x')
ylabel('y')
title('Aproximacia dat')
hold on
plot(x,y1a,'r-x','LineWidth',2)
legend('Data','Linearna aproximacia','Location','Best')


disp('---------------------------------------')
disp('Kvadraticka aproximacia: y=b0+b1*x+b2*x^2')
n=length(x);
A2=[n sum(x) sum(x.^2);
    sum(x) sum(x.^2) sum(x.^3);
    sum(x.^2) sum(x.^3) sum(x.^4);]
B2=[sum(y);
    sum(y.*x);
    sum(y.*(x.^2))];
x2=A2\B2;
b0=x2(1);
b1=x2(2);
b2=x2(3);

y2a=b2*x.^2 + b1*x + b0;
E2=sum((y-y2a).^2)
Kd2=1-E2/sum((y-mean(y)).^2)

figure
plot(x,y,'o','LineWidth',2)

grid on
xlabel('x')
ylabel('y')
title('Aproximacia dat')
hold on
plot(x,y2a,'r-x','LineWidth',2)
legend('Data','Kvadraticka aproximacia','Location','Best')


disp('---------------------------------------')
disp('Kubicka aproximacia: y=b0+b1*x+b2*x^2+b3*x^3')
n=length(x);
A3=[n sum(x) sum(x.^2) sum(x.^3);
    sum(x) sum(x.^2) sum(x.^3) sum(x.^4);
    sum(x.^2) sum(x.^3) sum(x.^4) sum(x.^5);
    sum(x.^3) sum(x.^4) sum(x.^5) sum(x.^6);]
B3=[sum(y);
    sum(y.*x);
    sum(y.*(x.^2));
    sum(y.*(x.^3))];

x3=A3\B3;
b0=x3(1);
b1=x3(2);
b2=x3(3);
b3=x3(4);

y3a=b3*x.^3 + b2*x.^2 + b1*x + b0;
E3=sum((y-y3a).^2)
Kd3=1-E3/sum((y-mean(y)).^2)

figure
plot(x,y,'o','LineWidth',2)

grid on
xlabel('x')
ylabel('y')
title('Aproximacia dat')
hold on
plot(x,y3a,'r-x','LineWidth',2)
legend('Data','Kvadraticka aproximacia','Location','Best')


%%
disp('---------------------------------------')
disp('Predurcena Kubicka aproximacia: y=b0+b2*x^2+b3*x^3')
n=length(x);
A3p=[ones(size(x)) x.^2 x.^3];
B3p=y;

x3p=A3p\B3p
b0p=x3p(1);
b2p=x3p(2);
b3p=x3p(3);

y3pa=b3p*x.^3 + b2p*x.^2 + b0p;
E3p=sum((y-y3pa).^2)
Kd3p=1-E3p/sum((y-mean(y)).^2)

figure
plot(x,y,'o','LineWidth',2)

grid on
xlabel('x')
ylabel('y')
title('Aproximacia dat')
hold on
plot(x,y3pa,'r-x','LineWidth',2)
legend('Data','Kvadraticka aproximacia','Location','Best')


