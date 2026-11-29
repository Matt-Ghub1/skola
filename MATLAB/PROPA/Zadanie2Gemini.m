%% ========================================================================
%  PROPA - Zadanie 2: Jazdne vykony (Renault Megane III 1.6 16V)
%  ========================================================================
clear; clc; close all;

%% 1) Prevodove pomery
i0 = 4.214;                                   % stale prevodenie (rozvodovka)
ip = [2.559 1.777 1.321 1.028 0.837 0.714];   % prevodovka 1.-6. stupen
i  = ip * i0;                                 % celkovy prevod 1 x 6  (eta = 1)
np = numel(ip);                               % pocet stupnov vozidla

%% 2) Parametre vozidla a fyzikalne konstanty
m   = 1280;                      % hmotnost [kg]
Sx  = 1.804*1.423*0.8;           % celna plocha [m^2]
Cx  = 0.34;                      % sucinitel odporu vzduchu [-]
f   = 0.02;                      % koeficient valivého odporu [-]
stup = 0:0.05:0.3;               % sklony vozovky (tan alfa) 0 ... 30 %
g   = 9.81;                      % [m/s^2]
ro  = 1.25;                      % hustota vzduchu [kg/m^3]
Fg  = m*g;                       % tiaz vozidla [N]

% rozmery kolesa 205/55 R16
rkolesa = 40.64/200;             % polomer disku [m]  (16" = 40.64 cm, /2, /100)
Hpneu   = 205*0.55/1000;         % vyska profilu pneumatiky [m]
Rkp     = rkolesa + Hpneu;       % polomer kolesa s pneu [m]

%% 3) Nacitanie priebehu momentu motora a zakladne veliciny
try
    Mpriebeh = load("M2_megane3.txt");         % stlpce: otacky [1/min], moment [Nm]
    Mpriebeh = sortrows(Mpriebeh, 1);          % zoradenie podla otacok
catch
    warning('Súbor M2_megane3.txt nebol nájdený! Pre ukážku bežia fiktívne dáta, skontroluj si cestu k súboru.');
    ot_vz = (1000:500:6500)';
    M_vz  = [120 135 145 152 155 150 148 140 135 120 100 80]'; 
    Mpriebeh = [ot_vz, M_vz];
end

[otacky, unikatne_idx] = unique(Mpriebeh(:,1)); % Odstráni duplicity a zoradí otáčky
Mm = Mpriebeh(unikatne_idx, 2);                 % Priradí k nim správne hodnoty momentu
omega  = otacky*2*pi/60;               % [rad/s]
nmin   = min(otacky);  nmax = max(otacky);

Pm   = Mm.*omega/1000;                 % skutocny vykon motora [kW]
Pmax = max(Pm);                        % maximalny vykon [kW]
[Mmax, kM] = max(Mm);  nMmax = otacky(kM);   % max. moment a jeho otacky
[~, kP]    = max(Pm);  nPmax = otacky(kP);   % otacky max. vykonu

Pmi = Pmax*ones(size(otacky));         % idealny vykon [kW] (konstantny)
Mmi = (Pmax*1000)./omega;              % idealny moment motora [Nm] (hyperbola)

farby = lines(np);                     % farby pre 6 stupnov

%% 4) Rychlosti, momenty, sily a vykony na kolesach
vkm  = omega*Rkp*3.6;                  % rychlost bez prevodov [km/h] (N x 1)
vkm1 = vkm./i0;                        % rychlost len s rozvodovkou [km/h]
vkmp = vkm./i;                         % rychlost na stupnoch [km/h] (N x 6)
vms  = vkmp/3.6;                       % [m/s]

Mk = Mm.*i;                            % moment na kolesach [Nm]   (N x 6)
Fk = Mk./Rkp;                          % hnacia sila na kolesach [N] (N x 6)
Pk = Fk.*vms/1000;                     % hnaci vykon na kolesach [kW] (= Pm, eta=1)

% idealne priebehy na kolesach (vykon = konst. = Pmax)
vid  = linspace(5, max(vkmp(:)), 600)';        % [km/h]
Mkid = Pmax*1000*Rkp./(vid/3.6);               % idealny moment na kolesach [Nm]
Fkid = Pmax*1000./(vid/3.6);                   % idealna hnacia sila [N]

%% 5) Graf 1: moment bez prevodovky (len rozvodovka i0)
figure(1); clf;
plot(vkm1, Mm*i0, 'b-', 'LineWidth', 1.5); hold on;
plot(vkm1, Mmi*i0, 'r--', 'LineWidth', 1.5);
axis([0 max(vkm1)*1.05 0 max(Mm*i0)*1.5]);
grid on;
xlabel('Rýchlosť [km/h]'); ylabel('Krútiaci moment [Nm]');
legend('skutočný priebeh', 'ideálny priebeh', 'Location', 'best');
title('Krútiaci moment bez prevodovky (len rozvodovka)');

%% 6) Graf 2: vykon bez prevodovky
figure(2); clf;
plot(vkm1, Pm, 'b-', 'LineWidth', 1.5); hold on;
plot(vkm1, Pmi, 'r--', 'LineWidth', 1.5);
axis([0 max(vkm1)*1.05 0 Pmax*1.2]);
grid on;
xlabel('Rýchlosť [km/h]'); ylabel('Výkon motora [kW]');
legend('skutočný priebeh', 'ideálny priebeh', 'Location', 'best');
title('Výkon bez prevodovky (len rozvodovka)');

%% 7) Graf 3: moment na kolesach s prevodovkou
figure(3); clf;
clear h;
for j = 1:np
    h(j) = plot(vkmp(:,j), Mk(:,j), 'Color', farby(j,:), 'LineWidth', 1.5); hold on;
end
hid = plot(vid, Mkid, 'k--', 'LineWidth', 1.5);
axis([0 max(vkmp(:))*1.05 0 max(Mk(:))*1.1]);
grid on;
xlabel('Rýchlosť [km/h]'); ylabel('Krútiaci moment na kolesách [Nm]');
legend([h hid], [arrayfun(@(k) sprintf('%d. prevod',k), 1:np, 'UniformOutput', false), {'ideálny priebeh'}], ...
       'Location', 'northeast');
title('Krútiaci moment na kolesách s prevodovkou');

%% 8) Graf 4: vykon s prevodovkou
figure(4); clf;
clear h;
for j = 1:np
    h(j) = plot(vkmp(:,j), Pk(:,j), 'Color', farby(j,:), 'LineWidth', 1.5); hold on;
end
hid = plot([0 max(vkmp(:))*1.05], [Pmax Pmax], 'k--', 'LineWidth', 1.5);
axis([0 max(vkmp(:))*1.05 0 Pmax*1.2]);
grid on;
xlabel('Rýchlosť [km/h]'); ylabel('Výkon na kolesách [kW]');
legend([h hid], [arrayfun(@(k) sprintf('%d. prevod',k), 1:np, 'UniformOutput', false), {'ideálny priebeh'}], ...
       'Location', 'northwest');
title('Výkon na kolesách s prevodovkou (\eta = 1)');

%% 9) Jazdne odpory
Fval0 = @(v_kmh) f*Fg*ones(size(v_kmh));                % valivy odpor (rovina) [N]
Fvz0  = @(v_kmh) 0.5*ro*Cx*Sx*(v_kmh/3.6).^2;           % odpor vzduchu [N]
Fodp0 = @(v_kmh) Fval0(v_kmh) + Fvz0(v_kmh);            % celkovy odpor na rovine [N]
Fodp  = @(v_kmh, s) Fg*(f*cos(atan(s)) + sin(atan(s))) + Fvz0(v_kmh);   % so stupanim s

vv = linspace(0, max(vkmp(:))*1.05, 400)';              % os rychlosti pre odpory [km/h]

%% 10) Maximalna rychlost (vypocet)
%  Podmienka: hnacia sila = odpor na rovine  (Fk = Fval + Fvz)
vmax_j = nan(1,np);
for j = 1:np
    d = Fk(:,j) - Fodp0(vkmp(:,j));          % prebytok sily [N]
    if d(end) > 0
        vmax_j(j) = vkmp(end,j);             % obmedzene maximalnymi otackami motora
    else
        k = find(d(1:end-1) > 0 & d(2:end) <= 0, 1, 'last');
        if ~isempty(k)                       % linearna interpolacia priesecniku
            vmax_j(j) = vkmp(k,j) + (vkmp(k+1,j)-vkmp(k,j))*d(k)/(d(k)-d(k+1));
        end
    end
end
[vmax, jmax] = max(vmax_j);
n_vmax = vmax/3.6/Rkp*i(jmax)*30/pi;         % otacky motora pri vmax [1/min]
F_vmax = Fodp0(vmax);                        % sila pri vmax [N]
P_vmax = F_vmax*vmax/3.6/1000;               % vykon pri vmax [kW]

%% 11) Otacky preradovania (priesecniky sil susednych stupnov)
%  Preradi sa tam, kde ma vyssi stupen vacsiu hnaciu silu ako aktualny;
vg    = linspace(0, max(vkmp(:)), 4000)';
v_sw  = zeros(1,np-1);   n_sw = zeros(1,np-1);   n_zac = zeros(1,np-1);
for j = 1:np-1
    F1 = interp1(vkmp(:,j),   Fk(:,j),   vg, 'linear', NaN);
    F2 = interp1(vkmp(:,j+1), Fk(:,j+1), vg, 'linear', NaN);
    k  = find(~isnan(F1) & ~isnan(F2) & (F2 > F1), 1, 'first');
    if isempty(k), v_sw(j) = vkmp(end,j); else, v_sw(j) = vg(k); end
    n_sw(j)  = v_sw(j)/3.6/Rkp*i(j)  *30/pi;     % otacky pred preradenim [1/min]
    n_zac(j) = v_sw(j)/3.6/Rkp*i(j+1)*30/pi;     % otacky po preradeni    [1/min]
end

%% 12) Graf 5: pilovy diagram
figure(5); clf;
clear h;
n_start = [nmin n_zac];                          % zaciatocne otacky na kazdom stupni
n_end   = [n_sw nmax];                           % koncove otacky na kazdom stupni
for j = 1:np
    v1 = n_start(j)*pi/30*Rkp*3.6/i(j);
    v2 = n_end(j)  *pi/30*Rkp*3.6/i(j);
    h(j) = plot([v1 v2], [n_start(j) n_end(j)], '-', 'Color', farby(j,:), 'LineWidth', 2); hold on;
    if j < np
        plot([v2 v2], [n_end(j) n_zac(j)], 'k--', 'LineWidth', 1);   % pokles otacok pri radeni
    end
end
hn1 = plot([0 max(vkmp(:))*1.05], [nmin nmin], ':', 'Color', [.4 .4 .4], 'LineWidth', 1);
hn2 = plot([0 max(vkmp(:))*1.05], [nmax nmax], ':', 'Color', [.4 .4 .4], 'LineWidth', 1);
hv  = plot([vmax vmax], [0 nmax*1.1], 'r-.', 'LineWidth', 1.2);
axis([0 max(vkmp(:))*1.05 0 nmax*1.1]);
grid on;
xlabel('Rýchlosť [km/h]'); ylabel('Otáčky motora [1/min]');
legend([h hv], [arrayfun(@(k) sprintf('%d. prevod',k), 1:np, 'UniformOutput', false), ...
       {sprintf('v_{max} = %.1f km/h', vmax)}], 'Location', 'southeast');
title('Pílový diagram prevodového mechanizmu');

%% 13) Graf 6: hnacie sily a odpor na rovine (graficke urcenie vmax)
figure(6); clf;
clear h;
for j = 1:np
    h(j) = plot(vkmp(:,j), Fk(:,j), 'Color', farby(j,:), 'LineWidth', 1.5); hold on;
end
hr = plot(vv, Fodp0(vv), 'k-', 'LineWidth', 2);
hm = plot(vmax, F_vmax, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
plot([vmax vmax], [0 F_vmax], 'r:');
axis([0 max(vkmp(:))*1.05 0 max(Fk(:))*1.1]);
grid on;
xlabel('Rýchlosť [km/h]'); ylabel('Sila [N]');
legend([h hr hm], [arrayfun(@(k) sprintf('F_k - %d. prevod',k), 1:np, 'UniformOutput', false), ...
       {'F_{odp} = F_f + F_w (rovina)', sprintf('v_{max} = %.1f km/h', vmax)}], 'Location', 'northeast');
title('Hnacie sily a jazdný odpor – maximálna rýchlosť');

%% 14) Graf 7: vykon na kolesach a vykon odporov (graficke urcenie vmax)
figure(7); clf;
clear h;
for j = 1:np
    h(j) = plot(vkmp(:,j), Pk(:,j), 'Color', farby(j,:), 'LineWidth', 1.5); hold on;
end
Podp0 = Fodp0(vv).*(vv/3.6)/1000;
hr = plot(vv, Podp0, 'k-', 'LineWidth', 2);
hm = plot(vmax, P_vmax, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
plot([vmax vmax], [0 P_vmax], 'r:');
axis([0 max(vkmp(:))*1.05 0 Pmax*1.2]);
grid on;
xlabel('Rýchlosť [km/h]'); ylabel('Výkon [kW]');
legend([h hr hm], [arrayfun(@(k) sprintf('P_k - %d. prevod',k), 1:np, 'UniformOutput', false), ...
       {'P_{odp} (rovina)', sprintf('v_{max} = %.1f km/h', vmax)}], 'Location', 'northwest');
title('Hnací výkon a výkon odporov – maximálna rýchlosť');

%% 15) Graf 8: hnacie sily a odpory pri roznych sklonoch
figure(8); clf;
clear h hs;
for j = 1:np
    h(j) = plot(vkmp(:,j), Fk(:,j), 'Color', farby(j,:), 'LineWidth', 1.5); hold on;
end
for s = 1:numel(stup)
    hs(s) = plot(vv, Fodp(vv, stup(s)), '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.2);
    text(vv(1)+1, Fodp(vv(1), stup(s)), sprintf('%d %%', round(stup(s)*100)), ...
         'FontSize', 8, 'VerticalAlignment', 'bottom');
end
axis([0 max(vkmp(:))*1.05 0 max(Fk(:))*1.1]);
grid on;
xlabel('Rýchlosť [km/h]'); ylabel('Sila [N]');
legend([h hs(1) hs(end)], [arrayfun(@(k) sprintf('F_k - %d. prevod',k), 1:np, 'UniformOutput', false), ...
       {'F_{odp}, sklon 0 %', sprintf('F_{odp}, sklon %d %%', round(stup(end)*100))}], 'Location', 'northeast');
title('Hnacie sily a jazdné odpory pri rôznom stúpaní');

%% 16) Pocet prevodovych stupnov (q_n = konst., priemerna hodnota)
q_k   = ip(1:end-1)./ip(2:end);            % stupnovanie medzi susednymi stupnami
q_avg = mean(q_k);                         % priemerne q_n
n_vyp = 1 + log(ip(1)/ip(end))/log(q_avg); % n = 1 + ln(i_1/i_n)/ln(q_n)
n_zaokr = round(n_vyp);

%% 17) Maximalna stupavost
Fvol  = Fk - Fvz0(vkmp);                                    % sila vhodna na stupanie [N]
arg   = min(max(Fvol/(Fg*sqrt(1+f^2)), -1), 1);
alfa  = asin(arg) - atan(f);                                % uhol stupania [rad]
s_pct = tan(alfa)*100;                                      % stupavost [%]
s_max = max(s_pct, [], 1);                                  % max. pre kazdy stupen [%]
a_max = atand(s_max/100);                                   % [deg]

% OPRAVENA CHYBA: Bezpecne najdenie rychlosti pri maximalnej stupavosti
[s_max1, idx_max1] = max(s_pct(:,1));
v_s1 = vkmp(idx_max1, 1);              

figure(9); clf;
clear h;
for j = 1:np
    h(j) = plot(vkmp(:,j), max(s_pct(:,j),0), 'Color', farby(j,:), 'LineWidth', 1.5); hold on;
end
axis([0 max(vkmp(:))*1.05 0 max(s_pct(:))*1.1]);
grid on;
xlabel('Rýchlosť [km/h]'); ylabel('Stúpavosť [%]');
legend(h, arrayfun(@(k) sprintf('%d. prevod',k), 1:np, 'UniformOutput', false), 'Location', 'northeast');
title('Stúpavosť vozidla na jednotlivých prevodových stupňoch');

%% 18) Vypis vysledkov
fprintf('\n================= VYSLEDKY =================\n');
fprintf('Polomer kolesa Rkp        = %.4f m\n', Rkp);
fprintf('Max. moment motora        = %.1f Nm pri %.0f 1/min\n', Mmax, nMmax);
fprintf('Max. vykon motora         = %.1f kW pri %.0f 1/min\n', Pmax, nPmax);
fprintf('\n--- Maximalna rychlost ---\n');
fprintf('vmax = %.1f km/h na %d. stupni (otacky %.0f 1/min, F = %.0f N, P = %.1f kW)\n', ...
        vmax, jmax, n_vmax, F_vmax, P_vmax);
fprintf('vmax podla jednotlivych stupnov [km/h]: %s\n', mat2str(round(vmax_j*10)/10));
fprintf('\n--- Preradovanie ---\n');
for j = 1:np-1
    fprintf('%d. -> %d.: v = %6.1f km/h, otacky %.0f -> %.0f 1/min\n', j, j+1, v_sw(j), n_sw(j), n_zac(j));
end
fprintf('\n--- Pocet stupnov ---\n');
fprintf('q_k = %s\n', mat2str(round(q_k*1000)/1000));
fprintf('q_n (priemer) = %.3f  ->  n = %.2f  ->  zaokruhlene %d stupnov\n', q_avg, n_vyp, n_zaokr);
fprintf('\n--- Stupavost ---\n');
for j = 1:np
    fprintf('%d. prevod: s_max = %5.1f %%  (alfa = %4.1f deg)\n', j, s_max(j), a_max(j));
end
fprintf('Max. stupavost vozidla (1. stupen) = %.1f %% pri v = %.1f km/h\n', s_max1, v_s1);