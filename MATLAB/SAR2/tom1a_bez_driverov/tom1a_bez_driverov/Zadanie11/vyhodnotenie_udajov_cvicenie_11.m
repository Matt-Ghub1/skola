
%% 11a bez prekmitu
load("meranie_11a_bez_prekmitu.mat")    
rpm11a(601:1:743)=rpm11a(end);
y_real = rpm11a(:);
load("sim_11a_bez_prekmitu.mat")    
y_mod  = rpm11a(:);

% 2. Výpočet percentuálnej zhody (Fit %) - štandard v MATLABe
fit_percent = (1 - norm(y_real - y_mod) / norm(y_real - mean(y_real))) * 100;

% 3. Alternatíva: Percentuálna chyba vzhľadom na rozsah (NRMSE %)
rmse = sqrt(mean((y_real - y_mod).^2));
chyba_percent = (rmse / (max(y_real) - min(y_real))) * 100;
% Výpis do Command Window
fprintf('Zhoda modelu (Fit): %.2f %%\n', fit_percent);
fprintf('Priemerná percentuálna odchýlka (NRMSE): %.2f %%\n', chyba_percent);

%% 11a s prekmitom
load("meranie_11a_s_prekmitom.mat")    
rpm11a(601:1:1006)=rpm11a(end);
y_real = rpm11a(:);
load("sim_11a_s_prekmitom.mat")    
y_mod  = rpm11a(:);

% 2. Výpočet percentuálnej zhody (Fit %) - štandard v MATLABe
fit_percent = (1 - norm(y_real - y_mod) / norm(y_real - mean(y_real))) * 100;

% 3. Alternatíva: Percentuálna chyba vzhľadom na rozsah (NRMSE %)
rmse = sqrt(mean((y_real - y_mod).^2));
chyba_percent = (rmse / (max(y_real) - min(y_real))) * 100;
% Výpis do Command Window
fprintf('Zhoda modelu (Fit): %.2f %%\n', fit_percent);
fprintf('Priemerná percentuálna odchýlka (NRMSE): %.2f %%\n', chyba_percent);

%% 11b bez prekmitu
load("meranie_11b_bez_prekmitu.mat")    
rpm11a(601:1:743)=rpm11a(end);
y_real = rpm11a(:);
load("sim_11b_bez_prekmitu.mat")    
y_mod  = rpm11a(:);

% 2. Výpočet percentuálnej zhody (Fit %) - štandard v MATLABe
fit_percent = (1 - norm(y_real - y_mod) / norm(y_real - mean(y_real))) * 100;

% 3. Alternatíva: Percentuálna chyba vzhľadom na rozsah (NRMSE %)
rmse = sqrt(mean((y_real - y_mod).^2));
chyba_percent = (rmse / (max(y_real) - min(y_real))) * 100;
% Výpis do Command Window
fprintf('Zhoda modelu (Fit): %.2f %%\n', fit_percent);
fprintf('Priemerná percentuálna odchýlka (NRMSE): %.2f %%\n', chyba_percent);

