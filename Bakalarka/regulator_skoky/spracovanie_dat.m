clear; clc; close all;

%% 1. Nacitanie dat (dopln nazov svojho .mat suboru)
load("meranie_skoky_20261130_145205.mat");   % nacita maticu logd: [t r y u yf]
Ts = 0.02;

%% 2. Orezanie vzletu (< 6 s) a pristatia (> 69 s)
idx = logd(:,1) >= 6 & logd(:,1) <= 69;
t_raw = logd(idx, 1) - logd(find(idx, 1), 1);
u_raw = logd(idx, 4);        % PWM [us]
y_raw = logd(idx, 3);        % surova vyska [mm]

%% 3. Prevod na presnu periodu Ts = 0.02 s a odcitanie pracovneho bodu
t  = (0:Ts:t_raw(end))';
u  = interp1(t_raw, u_raw, t, "previous");   % PWM sa medzi vzorkami drzi konstantne
y  = interp1(t_raw, y_raw, t, "linear");

du = u - mean(u);            % odchylka vstupu okolo 0 [us]
dy = y - mean(y);            % odchylka vysky okolo 0 [mm]

%% 4. Kontrola priebehov a spustenie ident
figure
subplot(2,1,1), plot(t, dy), grid on, ylabel("\Delta y [mm]")
subplot(2,1,2), plot(t, du), grid on, ylabel("\Delta u [\mus]"), xlabel("cas [s]")

ident