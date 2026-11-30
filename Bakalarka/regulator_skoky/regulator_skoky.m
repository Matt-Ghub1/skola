function regulator_skoky()
% REGULATOR_SKOKY  meranie dynamiky: ziadana vyska striedavo hLow <-> hHigh
%   vzlet -> drzanie hLow (tInit) -> nOpak x [hHigh (tStep), hLow (tStep)] -> pristatie
%
% Regulator je rovnaky PD(I) ako v regulator_vysky.m, firmver v Arduine sa NEMENI.
% Arduino kazdych ~20 ms posle riadok EC,PWM,vyska,vyska a prijme "<cislo>x".
% Ulozi sa meranie_skoky_<datum>.mat s maticou logd = [t r y u yf]
% (rovnake stlpce ako doteraz, spracovanie_udajov.m funguje bez zmeny).
%
% Je to funkcia (nie script) zamerne: onCleanup zastavi motor aj pri chybe / Ctrl+C.

%% ---------- PARAMETRE ----------
portName = "COM10";
Ts       = 0.02;         % perioda [s] (RolloverThreshold = 10 -> 20 ms)

uHover   = 1600;         % PWM okolo hoveru [us]
uMin     = 1000;
uMax     = 1900;

Kp = 1;  Ki = 0;  Kd = 0.15;
Imax = 80;               % limit integracnej zlozky [us]

% --- profil ziadanej vysky ---
hLow   = 250;            % nizsia hladina [mm]  (25 cm)
hHigh  = 400;            % vyssia hladina [mm]  (40 cm)
tStep  = 10;              % dlzka kazdeho stupna [s]
tInit  = 5;              % ustalenie na hLow po vzlete [s]
nOpak  = 3;              % pocet opakovani (hHigh + hLow = 1 opakovanie)
vSkok  = Inf;            % max. rychlost zmeny ziadanej [mm/s]; Inf = cisty skok

vUp        = 50;         % rychlost vzletu [mm/s]
vDown      = 50;         % rychlost pristavania [mm/s]
hEndMargin = 25;         % mm nad zaciatocnou vyskou -> vypnut motor
tLandMax   = 15;         % max. dlzka pristavania [s], potom motor stop

hMax = 650;              % bezpecnostny limit vysky [mm]

%% ---------- PRIPOJENIE ----------
s = serialport(portName, 115200, "Timeout", 1);
configureTerminator(s, "CR/LF");
cleanup = onCleanup(@() stopMotor(s)); %#ok<NASGU>

disp("Cakam na Arduino (po otvoreni portu sa resetuje, rele ~10 s)...");
tWait = tic; buf = [];
while numel(buf) < 25
    if toc(tWait) > 40, error("Arduino neposiela data (senzor? port?)."); end
    v = readLine(s);
    if numel(v) == 4 && v(3) > 0 && v(3) < 4000
        buf(end+1) = v(3); %#ok<AGROW>
    end
end
y0 = median(buf);                       % vyska na zaciatku (na zemi)
fprintf("Zaciatocna vyska: %.0f mm\n", y0);

% odhad dlzky pokusu a casovy limit
tOdhad = (hLow-y0)/vUp + tInit + 2*nOpak*tStep + (hLow-y0)/vDown;
tMax   = tOdhad + tLandMax + 10;
fprintf("Odhad dlzky pokusu: %.0f s (limit %.0f s)\n", tOdhad, tMax);

%% ---------- HLAVNA SLUCKA ----------
levels = repmat([hHigh hLow], 1, nOpak);   % postupnost hladin po vzlete
iStep  = 1;
phase  = 1;                             % 1 vzlet, 2 ustalenie, 3 skoky, 4 pristatie
r = y0; yf = y0; yfPrev = y0; yLast = y0; I = 0; u = uMin;
tPhase = tic; tStart = tic; tLastOk = tic;
logd = zeros(0,5);                      % [t r y u yf]
fname = "meranie_skoky_" + string(datetime("now","Format","yyyyMMdd_HHmmss")) + ".mat";

while true
    v = readLine(s);
    if numel(v) ~= 4
        if toc(tLastOk) > 1, warning("Vypadok dat - zastavujem."); break, end
        continue
    end
    tLastOk = tic;

    y = v(3);
    if y <= 0 || y > 4000, y = yLast; end    % chybne meranie ToF
    yLast = y;
    yf = 0.7*yf + 0.3*y;                     % jednoduchy filter sumu
    t  = toc(tStart);

    if y > hMax || t > tMax, break, end      % bezpecnostne konce

    % --- planovac ziadanej vysky ---
    switch phase
        case 1                               % vzlet na hLow
            r = min(r + vUp*Ts, hLow);
            if r >= hLow, phase = 2; tPhase = tic; end
        case 2                               % ustalenie na hLow
            if toc(tPhase) > tInit, phase = 3; iStep = 1; tPhase = tic; end
        case 3                               % skoky hHigh <-> hLow
            dr = levels(iStep) - r;
            r  = r + min(max(dr, -vSkok*Ts), vSkok*Ts);
            if toc(tPhase) > tStep
                iStep = iStep + 1; tPhase = tic;
                if iStep > numel(levels), phase = 4; end
            end
        case 4                               % pristatie
            r = max(r - vDown*Ts, y0);
            if y <= y0 + hEndMargin || toc(tPhase) > tLandMax, break, end
    end

    % --- PID ---
    e  = r - y;
    dy = (yf - yfPrev)/Ts;                   % derivacia z merania (nie z chyby)
    I  = I + Ki*e*Ts;
    I  = min(max(I, -Imax), Imax);
    u  = uHover + Kp*e + I - Kd*dy;
    u  = min(max(u, uMin), uMax);
    yfPrev = yf;

    u = round(u);
    write(s, sprintf('%dx', u), "char");
    logd(end+1,:) = [t r y u yf]; %#ok<AGROW>
    if mod(size(logd,1), 100) == 0, save(fname, "logd"); end   % priebezne ulozenie
end

stopMotor(s);

%% ---------- VYSLEDKY ----------
if ~isempty(logd)
    save(fname, "logd");
    fprintf("Ulozene: %s\n", fname);
    figure
    subplot(2,1,1)
    plot(logd(:,1), logd(:,2), "k--", logd(:,1), logd(:,3), "b"), grid on
    ylabel("vyska [mm]"), legend("ziadana","namerana")
    subplot(2,1,2)
    plot(logd(:,1), logd(:,4), "r"), grid on
    xlabel("cas [s]"), ylabel("PWM [us]")
    fprintf("Priemerna perioda: %.1f ms\n", 1000*mean(diff(logd(:,1))));
end
end

%% ---------- POMOCNE FUNKCIE ----------
function v = readLine(s)
% precita jeden riadok a vrati cisla; pri chybe/stavovej sprave vrati []
line = readline(s);
if isempty(line), v = []; return, end
v = str2double(split(line, ","));
if any(isnan(v)), v = []; end
end

function stopMotor(s)
try
    write(s, "1000x", "char");
    pause(0.2);
catch
end
end
