clc, close all;

load('meranie_let_20261126_151303.mat')
PWM=logd(:,4);
time=logd(:,1);
ToF=logd(:,5);
pozadovana_v=logd(:,2);

Ts = mean(diff(time));
idx = time >= 1 & time <= 25;       % úsek, kde sa sústava reálne hýbe

u0 = mean(PWM(idx));  y0 = mean(ToF(idx));
data = iddata(ToF(idx)-y0, PWM(idx)-u0, Ts);

N  = floor(numel(data.y)/2);
ze = data(1:N);        % odhad
zv = data(N+1:end);    % validácia

% rôzne štruktúry
sys_a = tfest(ze, 2, 0);
sys_b = tfest(ze, 2, 1);
sys_c = procest(ze, 'P1I');         % integrátor + 1. rád
sys_d = ssest(ze, 2);               % stavový model, v uzavretej slučke bývá lepší

compare(zv, sys_a, sys_b, sys_c, sys_d)   % pozri fit %

% letove_data=iddata(ToF,PWM,0.0195)

sys_final=sys_a;
[num, den]= tfdata(sys_final, 'v')
save('model_b.mat','sys_final','u0','y0','Ts')


%% simulink upravy
t0 = time(idx);
t  = t0 - t0(1);                      % začína v 0
simIn_u   = [t, PWM(idx) - u0];       % vstup modelu (odchýlka)
simIn_ToF = [t, ToF(idx)];            % namerana vyska pre porovnanie

sys_ss = idss(sys_final);
x0 = findstates(sys_ss, data, Inf);   % počiatočný stav, aby model štartoval tam, kde meranie


%% state space
tu = (0:Ts:t(end))';                       % rovnomerný čas
uu = interp1(t, PWM(idx) - u0, tu);        % vstup na rovnomernej mriežke
ym = interp1(t, ToF(idx), tu);             % namerana vyska

sys_ss = idss(sys_final);                  % rovnaký model ako pre x0
x0 = findstates(sys_ss, data, Inf);
A = sys_ss.A; B = sys_ss.B; C = sys_ss.C; D = sys_ss.D;

y = lsim(ss(A,B,C,D), uu, tu, x0);

figure, plot(tu, ym), hold on, plot(tu, y + y0), grid on
legend('namerana','model'), xlabel('cas [s]'), ylabel('vyska [mm]')

%% regulator na model
Kp = 0.5;  Kd = 0.15;  Ts = 0.02;

tr = (0:Ts:40)';
r  = interp1([0 2 4 14 16 40], y0 + [0 0 60 60 0 0], tr);   % rampa hore, držanie, rampa dole
simIn_r = [tr r];
%% vypis dolezitych kriterii
%% vypis dolezitych kriterii
G = tf(sys_final)            % prenosová funkcia
p = pole(G)                  % póly
z = zero(G)                  % nuly
K = dcgain(G)                % statické zosilnenie [mm/us]
damp(G)                      % wn a zeta pólov

figure, pzmap(G), grid on                      % póly a nuly
figure, step(G*10), grid on                    % odozva na skok PWM o +10 us
figure, compare(zv, sys_final), grid on        % fit na validačných dátach
figure, resid(zv, sys_final)                   % reziduá

figure, rlocus(G), grid on                     % pri akom Kp stratí slučka stabilitu
Creg = pidtune(G, 'PIDF', 0.3)                 % PID s priečnou frekvenciou 0,3 rad/s
figure, margin(Creg*G), grid on                % rezervy v zosilnení a fáze