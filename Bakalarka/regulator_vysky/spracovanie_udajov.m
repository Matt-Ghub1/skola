load('meranie_let_20261126_151303.mat')
PWM=logd(:,4);
time=logd(:,1);
ToF=logd(:,5);
pozadovana_v=logd(:,2);

letove_data=iddata(ToF,PWM,0.0195)


