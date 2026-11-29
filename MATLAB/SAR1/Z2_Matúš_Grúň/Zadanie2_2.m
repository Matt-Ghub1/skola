close all
clear
% kmitanie

load subor36_2rad.mat
figure
plot(t,y,'b-',LineWidth=2);
xlabel 'čas t'
ylabel 'y(t)'
title 'kmitavý systém'
grid on


tk=[11 21.5 31.5]
A=[32.2322 18.8887 24.4223]

%vypocet pomocnych premennych
a1=A(1)-A(2);
a2=abs(A(2)-A(3));

%vypocet parametrov
theta=log(a2/a1);
b=-theta/sqrt(pi^2 + theta^2)
n=2;
pom=1/(pi*n)*(tk(n+1)-tk(1));
T0=pom*sqrt(1-b^2)

D=1/n*sum(tk(1:n))-(n+1)/(2*n)*(tk(n+1)-tk(1))
if D<0, D=0, end

K=y(end)

G=tf(K,[T0^2 2*b*T0 1],'iodelay',D)

[h1,t1]=step(G);
hold on
plot(tk(1), A(1), 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
text(tk(1) + 1, A(1) + 0.05, sprintf('(t=%.2f, y=%.3f)', tk(1), A(1)), 'FontSize', 10)
plot(tk(2), A(2), 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
text(tk(2) + 1, A(2) + 0.05, sprintf('(t=%.2f, y=%.3f)', tk(2), A(2)), 'FontSize', 10)
plot(tk(3), A(3), 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'r')
text(tk(3) + 1, A(3) + 0.05, sprintf('(t=%.2f, y=%.3f)', tk(3), A(3)), 'FontSize', 10)

plot(t1,h1,'r-',LineWidth=1);
legend('Data','aproximation','Location','best')

% kvalita aproximacie
h1_interp = interp1(t1, h1, t, 'linear', 'extrap');
E = sum((y - h1_interp).^2)
Kd = 1 - E / sum((y - mean(y)).^2)

%vypocet polov
polyG=pole(G)       %roots([T0^2 2*b*T0 1])

omegav=abs(imag(polyG(1)))
alpha=abs(real(polyG(1)))
omegan=sqrt(omegav^2+alpha^2)

%z prenosovej f.
omegan1=1/T0
[omegan omegan1]

%z periody kmitov
Tk=tk(3)-tk(1);
omegav_T=(2*pi)/Tk

[omegav omegav_T]


% Zobrazenie polov v komplexnej rovine
figure('Name','zobrazenie pólov')
hold on
plot(real(polyG(1)),imag(polyG(1)),'rx','MarkerSize',10)
plot(real(polyG(2)),imag(polyG(2)),'rx','MarkerSize',10)
grid on
xlabel('real')
ylabel('imag')
title('póly')

% Bonus - lsqcurvefit
model = @(p,t) p(1)*(1 - exp(-p(2)/p(3)*t).*(cos(sqrt(1-p(2)^2)/p(3)*t) + p(2)/sqrt(1-p(2)^2)*sin(sqrt(1-p(2)^2)/p(3)*t)));

t_shift = t - D;
mask = t_shift >= 0;

p0 = [K, b, T0];
p_opt = lsqcurvefit(model, p0, t_shift(mask), y(mask));

K_opt = p_opt(1)
b_opt = p_opt(2)
T0_opt = p_opt(3)

G_opt = tf(K_opt, [T0_opt^2, 2*b_opt*T0_opt, 1], 'iodelay', D);
[h_opt, t_opt] = step(G_opt);

figure('Name','lsqcurvefit')
hold on
plot(t, y, 'black-', LineWidth=2)
plot(t1, h1, 'r.', LineWidth=1.5)
plot(t_opt, h_opt, 'g-.', LineWidth=1.5)
legend('data','identifikácia','lsqcurvefit','Location','best')
xlabel('čas t'), ylabel('y(t)')
title('optimalizácia lsqcurvefit')
grid on

% syms s tau
% G=K/(T0^2*s^2 + 2*b*T0*s + 1) *exp(-D*s);
% h=ilaplace(G)
% simplify(h,Steps=50)

syms tau
alpha_s = b/T0;
omv = sqrt(1-b^2)/T0;

h_clean = K * (1 - exp(-alpha_s*tau)*(cos(omv*tau) + (b/sqrt(1-b^2))*sin(omv*tau)));
vpa(h_clean, 4)

h_opt_interp = interp1(t_opt, h_opt, t, 'linear', 'extrap');
E_opt = sum((y - h_opt_interp).^2)
Kd_opt = 1 - E_opt / sum((y - mean(y)).^2)

fprintf('--- Identifikácia ---\n')
fprintf('E  = %.4f\n', E)
fprintf('Kd = %.4f\n', Kd)
fprintf('--- lsqcurvefit ---\n')
fprintf('E  = %.4f\n', E_opt)
fprintf('Kd = %.4f\n', Kd_opt)
