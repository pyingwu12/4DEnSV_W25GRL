%------------------------
% EnSV for Lorenz 96 model
% by PY Wu, 2024.09.10
%------------------------
clear; %close all

dt = 0.01;
nvar = 80; 
ensize = 400;

%---model---
astep = 520; 
% astep = 500; 
Xf=main_DA(nvar,dt,ensize,astep); %Xf(model, ens, time) 
%%
%------ ESV start -------------------------------
esz = nvar/2;     % ensemble size
t0 = 1;  trgt = 20;   %20step=1days
tt = t0 + trgt;   t2 = tt;
prd1 = 0;  prd2 = 0;  %!!!!!!!!!!!! 2025.6.1
n=1;
trgAt = n:n+9; trgAs = trgAt;
%---
nrm = 0; G1s='all';G2s = 'y'; % all grids ||_s
% nrm = 1; G1s='mean';G2s = 'y';% spatial mean ||_a
 % nrm = 2; G1s='mean';G2s = 'dy/dt';% spatial mean ||_tA
 % nrm = 3; G1s='mean';G2s = 'd^2y/d^2t';
 % nrm = 4; G1s='mean'; G2s = 'y-y(t/2)'; ||_t

%--- perform ESV

p = randperm(ensize);p=p(1:esz); 
 
%--- one function for both original and new 4D -- @2025.02.17 
% original EnSV
ESVs = EnSV(Xf(:,p,:), esz, trgAs, t0, tt       ,tt ,t2, 0,dt); %<nrm&dt> do not work here
% 4DEnSV 
ESVt = EnSV(Xf(:,p,:), esz, trgAt, t0, t0+1+prd1,tt-prd2 ,t2, nrm,dt);


