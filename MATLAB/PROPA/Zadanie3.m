clear;
clc;
close all;

%% 1. NACITANIE DAT A KOREKCIA OFFSETU
data = load('m1.txt');      % nacitanie suboru[cite: 1]
t = data(:, 1);             % 1. stlpec: cas [s]
a_raw = data(:, 2);         % 2. stlpec: pozdlzne zrychlenie [m/s^2]

% Odstranenie statickej chyby (offsetu) v pokoji od 0 do 3.5 s
offset = mean(a_raw(t <= 3.5));
a = a_raw - offset;         % korigovane zrychlenie [m/s^2]

%% 2. VYPOCET RYCHLOSTI A DRAHY (LICHOBEZNIKOVA INTEGRACIA)
N = length(t);
v = zeros(N, 1);            % rychlost [m/s]
s = zeros(N, 1);            % draha [m]

for i = 2:N
    dt = t(i) - t(i-1);
    v(i) = v(i-1) + 0.5 * (a(i) + a(i-1)) * dt;
    s(i) = s(i-1) + 0.5 * (v(i) + v(i-1)) * dt;
end

v_kmh = v * 3.6;            % rychlost v [km/h]

%% 3. VYPOCET v1, vb, ve, sb, se A STREDNEHO PLNEHO BRZDNEHO SPOMALENIA dm
% Zaciatok brzdenia (maximum rychlosti)
[v1, idx_1] = max(v);
t1 = t(idx_1);
s1 = s(idx_1);

% Koniec brzdenia (zastavenie vozidla po case t1)
[~, pom_stop] = min(v(idx_1:end));
idx_stop = idx_1 + pom_stop - 1;
t_stop = t(idx_stop);
s_stop = s(idx_stop);

% Rychlosti vb (80 %) a ve (10 %)
vb = 0.8 * v1;
ve = 0.1 * v1;

% Casy tb a te v useku brzdenia
usek_v = v(idx_1:idx_stop);

[~, pom_b] = min(abs(usek_v - vb));
idx_b = idx_1 + pom_b - 1;
tb = t(idx_b);

[~, pom_e] = min(abs(usek_v - ve));
idx_e = idx_1 + pom_e - 1;
te = t(idx_e);

% Drahy sb a se od zaciatku brzdenia [m]
sb = s(idx_b) - s1;
se = s(idx_e) - s1;

% Stredne plne brzdne spomalenie dm [m/s^2]
dm = (vb^2 - ve^2) / (2 * (se - sb));

%% 4. FAZY BRZDENIA, CASY A DRAHY BRZDENIA
usek_a = a(idx_1:idx_stop);

% Koniec odozvy brzd (zaciatok strmeho poklesu pod -0.5 m/s^2)
pom_o = find(usek_a < -0.5, 1, 'first');
idx_odozva = idx_1 + pom_o - 1;
t_odozva = t(idx_odozva);

% Dosiahnutie plneho brzdneho spomalenia (prechod pod -7.0 m/s^2)
pom_p = find(usek_a <= -7.0, 1, 'first');
idx_plne = idx_1 + pom_p - 1;
t_plne = t(idx_plne);
s_plne = s(idx_plne);

% Zaciatok dobehu brzdenia (maximum spomalenia pred zastavenim)
[~, pom_d] = min(usek_a);
idx_dobeh = idx_1 + pom_d - 1;
t_dobeh = t(idx_dobeh);
s_dobeh = s(idx_dobeh);

% Casy [s]
t_o = t_odozva - t1;            % cas odozvy brzd
t_n = t_plne - t_odozva;        % cas nabehu brzdneho ucinku
t_z = t_plne - t1;              % cas pre zabrzdenie
t_u = t_dobeh - t_plne;         % cas ucinneho brzdenia
t_d = t_stop - t_dobeh;         % cas dobehu
t_brzd = t_stop - t1;           % celkovy cas brzdenia

% Drahy [m]
s_z = s_plne - s1;              % draha pre zabrzdenie
s_u = s_dobeh - s_plne;         % draha ucinneho brzdenia
s_brzd = s_stop - s1;           % brzdna draha vozidla
t_reakc = 0;                    % reakcny cas vodica [s]
s_draha_brzdenia = v1 * t_reakc + s_brzd; % celkova draha brzdenia

%% 5. VYPIS VYSLEDKOV DO COMMAND WINDOW
fprintf('================ VYSLEDKY MERANIA ================\n');
fprintf('v1 = %.2f km/h (%.3f m/s)   v case t1 = %.3f s\n', v1*3.6, v1, t1);
fprintf('vb = %.2f km/h (%.3f m/s)   v case tb = %.3f s\n', vb*3.6, vb, tb);
fprintf('ve = %.2f km/h (%.3f m/s)   v case te = %.3f s\n', ve*3.6, ve, te);
fprintf('sb = %.2f m\n', sb);
fprintf('se = %.2f m\n', se);
fprintf('dm = %.3f m/s^2\n', dm);
fprintf('--------------------------------------------------\n');
fprintf('Cas odozvy t_o = %.3f s\n', t_o);
fprintf('Cas nabehu t_n = %.3f s\n', t_n);
fprintf('Cas pre zabrzdenie t_z = %.3f s\n', t_z);
fprintf('Cas ucinneho brzdenia t_u = %.3f s\n', t_u);
fprintf('Celkovy cas brzdenia t_brzd = %.3f s\n', t_brzd);
fprintf('--------------------------------------------------\n');
fprintf('Draha pre zabrzdenie s_z = %.2f m\n', s_z);
fprintf('Brzdna draha s_brzd = %.2f m\n', s_brzd);
fprintf('Draha brzdenia (t_r = 0 s) = %.2f m\n', s_draha_brzdenia);
fprintf('==================================================\n');

%% 6. GRAF 1: PREHLAD PRIEBEHOV (PODLA VZORU)
figure(1);

subplot(3, 1, 1);
plot(t, a, 'b', 'LineWidth', 1.2);
grid on;
xline(t1, '--k', 't_1');
xline(tb, '--k', 't_b');
xline(te, '--k', 't_e');
xlabel('cas [s]');
ylabel('zrychlenie [m/s^2]');
title('Casovy priebeh zrychlenia vozidla');

subplot(3, 1, 2);
plot(t, v_kmh, 'r', 'LineWidth', 1.2);
grid on;
xline(t1, '--k', 't_1');
xline(tb, '--k', 't_b');
xline(te, '--k', 't_e');
xlabel('cas [s]');
ylabel('rychlost [km/h]');
title('Casovy priebeh rychlosti vozidla');

subplot(3, 1, 3);
plot(t, s, 'g', 'LineWidth', 1.2);
grid on;
xline(t1, '--k', 't_1');
xline(tb, '--k', 't_b');
xline(te, '--k', 't_e');
xlabel('cas [s]');
ylabel('draha [m]');
title('Casovy priebeh drahy vozidla');

%% 7. GRAF 2: FAZY A CASY BRZDENIA (ODDELENE CIARAMI)
figure(2);
plot(t, a, 'b', 'LineWidth', 1.5);
hold on;
grid on;

% Zvisle ciary oddelujuce jednotlive fazy brzdenia
xline(t1, '--k');
xline(t_odozva, '--k');
xline(t_plne, '--k');
xline(t_dobeh, '--k');
xline(t_stop, '--k');

% Jednoduche textove popisy faz v hornej casti grafu
text((t1 + t_odozva)/2, 1.3, '1. Odozva', 'HorizontalAlignment', 'center');
text((t_odozva + t_plne)/2, 1.3, '2. Nabeh', 'HorizontalAlignment', 'center');
text((t_plne + t_dobeh)/2, 1.3, '3. Ucinne brzdenie', 'HorizontalAlignment', 'center');
text((t_dobeh + t_stop)/2, 1.3, '4. Dobeh', 'HorizontalAlignment', 'center');

% Vodorovne ciary pre casy brzdenia v spodnej casti grafu
plot([t1 t_plne], [-8.8 -8.8], 'k', 'LineWidth', 1.2);
text((t1 + t_plne)/2, -8.5, sprintf('t_z = %.3f s', t_z), 'HorizontalAlignment', 'center');

plot([t_plne t_dobeh], [-8.8 -8.8], 'k', 'LineWidth', 1.2);
text((t_plne + t_dobeh)/2, -8.5, sprintf('t_u = %.3f s', t_u), 'HorizontalAlignment', 'center');

plot([t1 t_stop], [-9.5 -9.5], 'r', 'LineWidth', 1.2);
text((t1 + t_stop)/2, -9.2, sprintf('t_{brzd} = %.3f s', t_brzd), ...
    'HorizontalAlignment', 'center', 'Color', 'r');

xlim([8.8 12.2]);
ylim([-10 2]);
xlabel('cas [s]');
ylabel('zrychlenie [m/s^2]');
title('Fazy a casy brzdenia');

%% 8. GRAF 3: DRAHY PRI BRZDENI (ODDELENE CIARAMI)
figure(3);
plot(t, s, 'g', 'LineWidth', 1.5);
hold on;
grid on;

% Zvisle ciary pre klucove casy brzdenia
xline(t1, '--k', 't_1');
xline(t_plne, '--k', 't_{plne}');
xline(t_stop, '--k', 't_{stop}');

% Vodorovne ciary pre urovne drahy
yline(s1, ':k');
yline(s_plne, ':k');
yline(s_stop, ':k');

% Popisy drah priamo v grafe
text(t_plne + 0.05, (s1 + s_plne)/2, sprintf('Draha pre zabrzdenie s_z = %.2f m', s_z));
text(t_stop + 0.05, (s1 + s_stop)/2, sprintf('Brzdna draha s_{brzd} = %.2f m', s_brzd));

xlim([8.8 12.8]);
ylim([35 62]);
xlabel('cas [s]');
ylabel('draha [m]');
title('Draha pre zabrzdenie a brzdna draha');