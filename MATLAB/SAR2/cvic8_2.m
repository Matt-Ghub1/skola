%% 8. cvicenie - hydraulicky system: stavovy regulator, pozorovatel, integracna zlozka
clear, close all, clc
run('cvic6.m')          % nacita parametre sustavy a matice A, B, C, D
close all

steptime = 1500;        % cas skoku zelanej hodnoty w
Tsim = 4000;
final_value = 0.02;     % skok o 2 % (z 10 cm na 10.2 cm)

%% 1) STAVOVY REGULATOR (stavy su merane)
disp('riaditelnost:')
det(ctrb(A,B))          % nenulovy -> riaditelny
rank(ctrb(A,B))         % 2 = rad systemu
poly_A = eig(A)         % povodne poly (-0.0054, -0.0488) - system je pomaly

lambda = [-0.4 -0.075]  % zvolene poly URO (rychlejsie ako povodne)
R = place(A,B,lambda)   % zosilnenie stavoveho regulatora
A_uro = A - B*R;        % matica URO
eig(A_uro)              % kontrola: ma vyjst presne lambda
f0 = 1/(C'*inv(-A_uro)*B) % predfilter, aby bola ustalena hodnota y = w

sim('cvic6_8sim.slx',Tsim)

figure('Name','1. Stavovy regulator')
subplot(3,1,1)
plot(h2_nelin.Time,h2_nelin.Data*100,'r', h2_lin.Time,h2_lin.Data*100,'g:', w.Time,w.Data*100,'b--','LineWidth',1.5); grid on
xlabel('cas [s]'), ylabel('h_2 [cm]')
legend('h_2 nelinearny','h_2 linearny','w','Location','Best')
title('Stavova regulacia - cely experiment')

subplot(3,1,2)
plot(h2_nelin.Time,h2_nelin.Data*100,'r', h2_lin.Time,h2_lin.Data*100,'g:', w.Time,w.Data*100,'b--','LineWidth',1.5); grid on
axis([1400 2000 9.95 10.35])
xlabel('cas [s]'), ylabel('h_2 [cm]')
legend('h_2 nelinearny','h_2 linearny','w','Location','Best')
title('Detail skoku (1500 s)')

subplot(3,1,3)
plot(q1_out.Time,q1_out.Data,'LineWidth',1.5); hold on
yline(Qmax,'r--','Q_{max}'); grid on
axis([0 Tsim 0 1.5*Qmax])
xlabel('cas [s]'), ylabel('q_1 [m^3/s]')
title('Akcny zasah (detail okolo pracovneho bodu)')

%% 2) POZOROVATEL (nemeriame h1, merame len h2)
disp('pozorovatelnost:')
det(obsv(A,C'))         % nenulovy -> pozorovatelny
rank(obsv(A,C'))

lambda_p = [-1 -0.2]    % poly pozorovatela: 2-5x rychlejsie ako poly regulatora
L = place(A',C,lambda_p)' % zosilnenie pozorovatela

% State-Space blok v Simulinku: x_hat' = (A-L*C')x_hat + [B L]*[du; dy]
Ao = A - L*C';
Bo = [B L];
Co = eye(2);
Do = zeros(2,2);
x0_obs = [-0.03; -0.02]; % pociatocny odhad (odchylky od PB) - zamerne zly, nech je vidno zbiehanie

sim('cvic8_pozorovatel.slx',Tsim)

figure('Name','2a. Pozorovatel - odhad stavov')
subplot(2,1,1)
plot(h1_nelin.Time,h1_nelin.Data*100,'r', xhat.Time,(xhat.Data(:,1)+h1p)*100,'b--','LineWidth',1.5); grid on
xlabel('cas [s]'), ylabel('h_1 [cm]')
legend('h_1 skutocne','h_1 odhad','Location','Best')
title('Pozorovatel - nemerany stav h_1')

subplot(2,1,2)
plot(h2_nelin.Time,h2_nelin.Data*100,'r', xhat.Time,(xhat.Data(:,2)+h2p)*100,'b--','LineWidth',1.5); grid on
xlabel('cas [s]'), ylabel('h_2 [cm]')
legend('h_2 skutocne','h_2 odhad','Location','Best')
title('Pozorovatel - merany stav h_2')

figure('Name','2b. Pozorovatel - spravanie systemu')
subplot(3,1,1)
plot(h2_nelin.Time,h2_nelin.Data*100,'r', h2_lin.Time,h2_lin.Data*100,'g:', w.Time,w.Data*100,'b--','LineWidth',1.5); grid on
xlabel('cas [s]'), ylabel('h_2 [cm]')
legend('h_2 nelinearny','h_2 linearny','w','Location','Best')
title('Riadenie s pozorovatelom - cely experiment')

subplot(3,1,2)
plot(h2_nelin.Time,h2_nelin.Data*100,'r', h2_lin.Time,h2_lin.Data*100,'g:', w.Time,w.Data*100,'b--','LineWidth',1.5); grid on
axis([1400 2000 9.95 10.35])
xlabel('cas [s]'), ylabel('h_2 [cm]')
legend('h_2 nelinearny','h_2 linearny','w','Location','Best')
title('Detail skoku (1500 s)')

subplot(3,1,3)
plot(q1_out.Time,q1_out.Data,'LineWidth',1.5); hold on
yline(Qmax,'r--','Q_{max}'); grid on
axis([0 Tsim 0 1.5*Qmax])
xlabel('cas [s]'), ylabel('q_1 [m^3/s]')
title('Akcny zasah s pozorovatelom')

%% 3) INTEGRACNA ZLOZKA (vstupna porucha)
% rozsireny system: stavy [dh1; dh2; xi],  xi' = -dy (+ dw)
Aa = [A zeros(2,1); -C' 0];
Ba = [B; 0];
rank(ctrb(Aa,Ba))       % 3 -> rozsireny system je riaditelny

lambda_i = [-0.4 -0.075 -0.1] % tri poly (pridany treti pre integrator)
K = place(Aa,Ba,lambda_i)
KR = K(1:2)             % zosilnenie na stavy
KI = -K(3)              % K(3) vychadza zaporne, v scheme pouzi KI = -K(3) (kladne)

t_d = 2500;             % cas poruchy
d_val = 0.1*q1p;        % porucha na vstupe: +10 % z q1p

sim('cvic8_integral.slx',Tsim)

figure('Name','3. Integracna zlozka')
subplot(3,1,1)
plot(h2_nelin.Time,h2_nelin.Data*100,'r', h2_lin.Time,h2_lin.Data*100,'g:', w.Time,w.Data*100,'b--','LineWidth',1.5); grid on
xlabel('cas [s]'), ylabel('h_2 [cm]')
legend('h_2 nelinearny','h_2 linearny','w','Location','Best')
title('S integracnou zlozkou - cely experiment')

subplot(3,1,2)
plot(h2_nelin.Time,h2_nelin.Data*100,'r', h2_lin.Time,h2_lin.Data*100,'g:', w.Time,w.Data*100,'b--','LineWidth',1.5); grid on
axis([1400 3200 9.95 10.35])
xlabel('cas [s]'), ylabel('h_2 [cm]')
legend('h_2 nelinearny','h_2 linearny','w','Location','Best')
title('Detail skoku (1500 s) a potlacenia poruchy (2500 s)')

subplot(3,1,3)
plot(q1_out.Time,q1_out.Data,'LineWidth',1.5); hold on
yline(Qmax,'r--','Q_{max}'); grid on
axis([0 Tsim 0 1.5*Qmax])
xlabel('cas [s]'), ylabel('q_1 [m^3/s]')
title('Akcny zasah (zvysenie pri skoku 1500 s a pokles pri poruche 2500 s)')