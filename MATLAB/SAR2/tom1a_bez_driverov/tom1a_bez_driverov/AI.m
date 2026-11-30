clear; clc; close all;

%% 1. NACITANIE A ZOBRAZENIE SUROVYCH DAT Z data.mat
load('data.mat');
tout = tout(:);
rpm  = rpm(:);
u    = u(:);
w    = w(:);

fprintf('Rozsah u:   [%.3f, %.3f]\n', min(u), max(u));
fprintf('Rozsah w:   [%.3f, %.3f]\n', min(w), max(w));
fprintf('Rozsah rpm: [%.1f, %.1f]\n\n', min(rpm), max(rpm));

figure('Name', '1. Surove data z data.mat');
subplot(2,1,1);
plot(tout, rpm, 'b', 'LineWidth', 1.2); hold on;
plot(tout, w, 'k--', 'LineWidth', 1.2);
grid on;
ylabel('Otacky [ot/min]');
title('Namerane priebehy v data.mat');
legend('rpm (merane)', 'w (ziadana)', 'Location', 'best');

subplot(2,1,2);
plot(tout, u, 'r', 'LineWidth', 1.2);
grid on;
xlabel('Cas tout [s]');
ylabel('Vstup u [%]');
legend('u (akcny zasah / vstup)', 'Location', 'best');

%% 2. IDENTIFIKACIA SUSTAVY 1. RADU S DOPRAVNYM ONESKORENIM
% Hladame najvacsi skok vo vektore u (okrem poslednej vzorky pri zastaveni)
du_vec = diff(u(1:end-1));
[max_du, idx_skok] = max(abs(du_vec));

if max_du > 0.05
    i0 = idx_skok + 1;
    u0 = mean(u(max(1, i0-10) : i0-1));
    % Ak je v zazname este dalsi skok neskor, ohranicime koniec ustaleného stavu
    dalsi = find(abs(diff(u(i0+2:end-1))) > 0.5 * max_du, 1, 'first');
    if isempty(dalsi)
        if_idx = length(rpm) - 1;
    else
        if_idx = i0 + dalsi;
    end
    u1 = mean(u(i0 : min(if_idx, i0+15)));
    y0 = mean(rpm(max(1, i0-10) : i0-1));
else
    % Ak bol vstup konstantny od casu t = 0
    i0 = 1;
    if_idx = length(rpm) - 1;
    u0 = 0;
    u1 = mean(u(1:min(15, if_idx)));
    y0 = rpm(1);
end

du    = u1 - u0;
y_inf = mean(rpm(max(i0, if_idx-15) : if_idx));
dy    = y_inf - y0;

% Najdenie indexu id (koniec dopravneho oneskorenia - prekrocenie 2 % zmeny)
prah = 0.02 * abs(dy);
rel_id = find(abs(rpm(i0:if_idx) - y0) > prah, 1, 'first');
if isempty(rel_id)
    rel_id = 1;
end
id = i0 + rel_id - 1;
TD = (id - i0) * Ts;

% Redukovany priebeh otr od konca dopravneho oneskorenia po ustalenie
otr = rpm(id : if_idx);

% Zosilnenie kp (vzorec B.3)
kp = dy / du;

% Normovana prechodova charakteristika (vzorec B.4) a casova konstanta Tp (vzorec B.6)
otn = (otr - y0) / dy;
Tp  = Ts * sum(1 - otn);

% Kontrola z 63.2 % ustalenej hodnoty
idx_63 = find(otn >= 0.632, 1, 'first');
Tp_63  = (idx_63 - 1) * Ts;

% Parametre prenosu Gp(s) = Ks / (s + a) * exp(-TD*s)
a  = 1 / Tp;
Ks = kp / Tp;

fprintf('=== VYSLEDKY IDENTIFIKACIE TOM1A ===\n');
fprintf('Skok vstupu u: z %.2f na %.2f (du = %.2f) v case t0 = %.2f s\n', u0, u1, du, tout(i0));
fprintf('Zosilnenie kp     = %.4f [(ot/min)/%%]\n', kp);
fprintf('Cas. konstanta Tp = %.4f [s]  (kontrola 63.2%%: %.4f s)\n', Tp, Tp_63);
fprintf('Oneskorenie TD    = %.4f [s]\n', TD);
fprintf('Parameter Ks      = %.4f\n', Ks);
fprintf('Parameter a       = %.4f [1/s]\n\n', a);

% Overenie identifikacie grafom
tcom  = (0 : (if_idx - i0))' * Ts;
otcom = kp * (1 - exp(-(tcom - TD) / Tp)) * du + y0;
otcom(1 : max(1, id - i0)) = y0;

figure('Name', '2. Overenie identifikacie');
plot(tcom, rpm(i0:if_idx), 'b', 'LineWidth', 1.5); hold on;
plot(tcom, otcom, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('Cas t [s]');
ylabel('Otacky ventilatora y [ot/min]');
title('Porovnanie nameranej a identifikovanej prechodovej charakteristiky');
legend('Namerana (data.mat)', 'Identifikovana (model)', 'Location', 'southeast');

%% 3. CVICENIE 9: P REGULATOR SO STATICKOU KOMPENZACIOU
Tc_P   = 1.0;
KP_reg = (1 / Tc_P - a) / Ks;
K_ff   = a / Ks;

fprintf('=== CVICENIE 9: P REGULATOR ===\n');
fprintf('KP_reg = %.5f\n', KP_reg);
fprintf('Staticka kompenzacia (a/Ks) = %.5f\n\n', K_ff);

%% 4. CVICENIE 10: PI REGULATORY GR(s) = Kc * (1 + 1/(Ti*s))
w_step = 5000;   % ziadana hodnota otacok [ot/min]

% a) Bez dopravneho oneskorenia
Kc_a = 1 / kp;
Ti_a = Tp;

% b1) Skogestad: lambda1 = -0.5
Tc1   = -1 / (-0.5);
Kc_b1 = Tp / (kp * (Tc1 + TD));
Ti_b1 = Tp;

% b2) Skogestad: lambda2 = -1
Tc2   = -1 / (-1);
Kc_b2 = Tp / (kp * (Tc2 + TD));
Ti_b2 = Tp;

% b3) Skogestad: lambda3 tak, aby akcny zasah nebol na obmedzeni (0 alebo 100 %)
u_ciel  = 75;
Tc3     = max(Tp / (kp * (u_ciel / w_step)) - TD, 2.5);
lambda3 = -1 / Tc3;
Kc_b3   = Tp / (kp * (Tc3 + TD));
Ti_b3   = Tp;

% Predvolene pre Simulink (lambda2 = -1)
Kc = Kc_b2;
Ti = Ti_b2;

fprintf('=== CVICENIE 10: PI REGULATORY ===\n');
fprintf('a)  Bez TD:         Kc = %.5f, Ti = %.4f s\n', Kc_a, Ti_a);
fprintf('b1) lambda1 = -0.5: Kc = %.5f, Ti = %.4f s (Tc = %.2f s)\n', Kc_b1, Ti_b1, Tc1);
fprintf('b2) lambda2 = -1.0: Kc = %.5f, Ti = %.4f s (Tc = %.2f s)\n', Kc_b2, Ti_b2, Tc2);
fprintf('b3) lambda3 = %.2f: Kc = %.5f, Ti = %.4f s (Tc = %.2f s)\n\n', lambda3, Kc_b3, Ti_b3, Tc3);

%% 5. SIMULACIA VSETKYCH 4 PI REGULATOROV (t = 0..20 s, di = -10 % v t = 10 s)
t = (0 : Ts : 20)';
N = length(t);
w_ref = w_step * ones(N, 1);
di = zeros(N, 1);
di(t >= 10) = -10;

param_PI = [Kc_a, Ti_a; Kc_b1, Ti_b1; Kc_b2, Ti_b2; Kc_b3, Ti_b3];
nazvy = {
    'a) Bez T_D (K_c = 1/k_p)', ...
    'b1) Skogestad \lambda_1 = -0.5', ...
    'b2) Skogestad \lambda_2 = -1', ...
    sprintf('b3) Skogestad \\lambda_3 = %.2f (bez saturacie)', lambda3)
};

Y_sim = zeros(N, 4);
U_sim = zeros(N, 4);
d_steps = max(1, round(TD / Ts));

for m = 1:4
    Kc_i = param_PI(m, 1);
    Ti_i = param_PI(m, 2);
    y = zeros(N, 1);
    u_vec = zeros(N, 1);
    I_state = 0;

    for k = 1:N-1
        e = w_ref(k) - y(k);
        u_raw = Kc_i * e + I_state + di(k);
        u_sat = min(100, max(0, u_raw));
        u_vec(k) = u_sat;

        if (u_raw == u_sat) || ((u_raw > 100) && (e < 0)) || ((u_raw < 0) && (e > 0))
            I_state = I_state + (Kc_i / Ti_i) * e * Ts;
        end

        if k > d_steps
            u_del = u_vec(k - d_steps);
        else
            u_del = 0;
        end

        y(k+1) = y(k) * exp(-a * Ts) + (Ks / a) * (1 - exp(-a * Ts)) * u_del;
    end
    u_vec(end) = u_vec(end-1);
    Y_sim(:, m) = y;
    U_sim(:, m) = u_vec;
end

figure('Name', '3. PI regulatory - porovnanie', 'Position', [100 100 900 620]);
subplot(2,1,1);
plot(t, w_ref, 'k--', 'LineWidth', 1.2); hold on;
plot(t, Y_sim, 'LineWidth', 1.5);
grid on;
xlabel('Cas t [s]');
ylabel('Otacky y(t) [ot/min]');
title(sprintf('Odozva y(t) na skok w = %d ot/min a poruchu di = -10 %% v t = 10 s (FAN 0-100 %%)', w_step));
legend(['Ziadana hodnota w', nazvy], 'Location', 'southeast');

subplot(2,1,2);
plot(t, U_sim, 'LineWidth', 1.5);
ylim([-5 105]);
grid on;
xlabel('Cas t [s]');
ylabel('Akcny zasah u(t) [%]');
title('Priebeh akcneho zasahu u(t) s obmedzenim 0-100 %');
legend(nazvy, 'Location', 'northeast');