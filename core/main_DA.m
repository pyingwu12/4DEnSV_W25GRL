function Xf = main_DA(nvar,dt,ensize,astep)
% clear; %close all

global F
F=8; 
%
xint=ones(nvar,1)*F;  xint(20)=xint(20)+0.1;    % homogenes initial condition & add a perterbation for initialization
%----spin up for the model-----
for itime=1: 100*0.2/dt
  xint=stepit(@lorenz96,xint,dt);    
end
%========TRUTH==============================================
nstep = 30*0.2/dt;    % total steps for integration
xt=zeros(nvar,nstep);
xt(:,1)=xint;
for itime = 1:nstep-1
  xt(:,itime+1)=stepit(@lorenz96,xt(:,itime),dt);    
end
%%
%=========OBS=============================================
obserr=2^0.5; 
obstep= 0.25 *0.2/dt;     % interval of observation (decided by the first number, unit:day) 
obs=zeros(nvar,floor(nstep/obstep));
p=0;
H=eye(nvar); %!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
for itime = obstep : obstep : nstep
   p=p+1; 
   obs(:,p) = xt(:,itime)+  randn(nvar,1)*obserr;   
end
%%
%=======ENSEMBLE==========================================
enpert=1;       % initial ensemble spread
sstep = 2 *0.2/dt;  % spin-up time
%---Perturb initial ensemble---------------
Xsp=zeros(nvar,ensize,sstep);
xi=xt(:,randi(nstep));
for vi=1:nvar    
    Xsp(vi,:,1)= xi(vi) + randn(1,ensize)*enpert; 
end
%---ensemble spin up---
for itime=1:sstep-1
   Xsp(:,:,itime+1)=stepit(@lorenz96en,Xsp(:,:,itime),dt);    
end
%%
infl = 1.1;
Xda=zeros(nvar,ensize,astep);   
p=0;  Xda(:,:,1)=Xsp(:,:,end);
for itime=1:astep-1
    if mod(itime,obstep)==0
       p=p+1; 

       Xb = Xda(:,:,itime);   y = obs(:,p);
      
       Xa = ETKF(Xb,y,H,obserr,infl);

       Xda(:,:,itime+1)=stepit(@lorenz96en,Xa,dt); 

    else  % if mod(ti,obstep)~=0
       Xda(:,:,itime+1)=stepit(@lorenz96en,Xda(:,:,itime),dt); 
    end
end

%%

fstep = 30*0.2/dt;    % length of fcst steps (decided by the first number, unit:day) 


Xf=zeros(nvar,ensize,fstep);   

Xf(:,:,1)=Xda(:,:,end);

for itime=1:fstep-1
   Xf(:,:,itime+1)=stepit(@lorenz96en,Xf(:,:,itime),dt);  
end
