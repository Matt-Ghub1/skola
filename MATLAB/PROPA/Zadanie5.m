% vypocet taziska pomocou faktoru stability >> rozchod kolies/2*vyska taziska
fi=0.8;   %[adhezia]
beta=12;  %[sklon stupen]
beta_r = deg2rad(beta);      %sklon v radianoch
V_max=190.3;   %[km/h]
R=30;          %[polomer zakruty]
g=9.81;        %[gravitacne zrychlenie]

%% 1. vypocet vsmax
V_Smax=11.3*sqrt((R*(fi+tan(beta_r)))/(1-fi*tan(beta_r)));   %68.3631 km/h
fprintf("maximalna rychlost pri zakrute s polomerom 30m, a sklonom 12 stupnov je>: %.4f [km/h]",V_Smax)

%% 2. vypocet uhla aby vozidlo nedostalo smyk pri ziadnej rychosti
A=V_max^2/(R*11.3^2) ;  % toto je iba konstanta na zjednodusenie vzorca, na papier som si robil vypocty
beta2_r = atan((A-fi)/(A*fi+1)); 

beta2 = rad2deg(beta2_r);       % potrebny sklon v stupnoch je to 45,3 stupna
V_Smax2 = 11.3*sqrt((R*(fi+tan(beta2_r)))/(1-fi*tan(beta2_r)))  %skuska spravnosti

fprintf("potrebny sklon v stupnoch je: %.4f",beta2)
%% vypocet Vpmax
ht= 0.5 ; %Výška ťažiska h = 0{,}50\text{ m}\) je stanovená štandardným konštrukčným odhadom \(h_t \approx 0{,}35 \cdot H\) z celkovej výšky vozidla H = 1,423 m
B= 1.5465;

V_pmax = 11.3*sqrt((R*(B/2 + ht*tan(beta_r)))/(ht - (B/2)*tan(beta_r)));
fprintf("maximalna rychlost vozidla pri zakrute s polomerom 30m, a sklonom 12 stupnov aby sa vozidlo neprevratilo je>: %.4f [km/h]",V_pmax)
%% vypocet uhla vypocet uhla aby sa vozidlo neprevratilo pri ziadnej rychosti

beta3_r = atan((A*ht - B/2)/(ht + A*B/2)); 
beta3= rad2deg(beta3_r);

fprintf("potrebny sklon vozovky v stupnoch aby sa neprevratilo: %.4f",beta3)
%% 5. prevratenie na bok
beta4_r=atan(B/(2*ht));
beta4= rad2deg(beta4_r)

%% 6. pri sklone 60
beta5_r=deg2rad(60)
ht_5= B/(2*tan(beta5_r))