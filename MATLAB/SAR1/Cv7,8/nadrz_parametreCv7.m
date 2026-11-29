% parametre pre nadrz
S=28; %plocha prierezu valcovej nadrze v cm2 
S0 = 0.07; %plocha vytokoveho prierezu druhej nadrze v cm2 (prva nadrz ma vytokovy prierez 10*S0
g = 981; % v cm/s^2
mi=0.63; % vytokovy koeficient
Tsim=1000

Q=0:0,5:8; 

for i=1;length(Q) 
    Q1=Q(i);
    sim('Schema_nadrz')
    H(i)=h(end);
end

table(Q',H','VariableNames',{'Q1' ,'h'})