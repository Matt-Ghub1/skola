clear
close all
clc

x=[0 0.3 0.8 1.1 1.6 2.3]'
y=[0.5 0.82 1.14 1.25 1.35 1.4]'

plot(x,y,'o-')

%vykreslenie polynomu 2. radu
p = polyfit(x,y,2)

%vyhodnotenie hodnot v x
y2 = polyval(p,x)
hold on
[x y y2]
plot(x,y,'bo-')
hold on

plot(x,y2,'rx-')

title('polynomialna aproximacia')
xlabel('x')
ylabel('y')
legend('data','aprox 2. radu','Location','Best')