function Xf = main_DA(nvar,dt,ensize,astep)
% clear; %close all

global F
F=8; 
% nvar=160;                % number of model variables
% dt=0.01; 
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
% figure; imagesc(xt);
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
% figure; imagesc(obs)
%%
%=======ENSEMBLE==========================================
enpert=1;       % initial ensemble spread
% ensize=1000;    % ensemble size
sstep = 2 *0.2/dt;  % spin-up time
%---Perturb initial ensemble---------------
Xsp=zeros(nvar,ensize,sstep);
xi=xt(:,randi(nstep));
for vi=1:nvar    
    Xsp(vi,:,1)= xi(vi) + randn(1,ensize)*enpert; 
   %!!give a climate state as initial mean instead of adding random error to truth value
end
%---ensemble spin up---
for itime=1:sstep-1
   Xsp(:,:,itime+1)=stepit(@lorenz96en,Xsp(:,:,itime),dt);    
end
% figure; plot(Xsp(:,:,1))
%%
%===========================================================
% astep = 26 *0.2/dt;   % length of DA steps (decided by the first number, unit:year) 

infl = 1.1;
Xda=zeros(nvar,ensize,astep);   
p=0;  Xda(:,:,1)=Xsp(:,:,end);
for itime=1:astep-1
    if mod(itime,obstep)==0
       p=p+1; 

       Xb = Xda(:,:,itime);   y = obs(:,p);
      
       Xa = ETKF(Xb,y,H,obserr,infl);

       % Xf_bar = mean(Xf,2);        Xf_prt = Xf - repmat(Xf_bar,1,ensize); 
       % Xf_spr = squeeze((sum(Xf_prt.^2,'all')/ensize/nvar).^0.5);  
       % Xa_bar = mean(Xa,2);        Xa_prt = Xa - repmat(Xa_bar,1,ensize); 
       % Xa_spr = squeeze((sum(Xa_prt.^2,'all')/ensize/nvar).^0.5);  
       % Xa_infl = repmat(Xa_bar,1,ensize) + Xa_prt * Xf_spr / Xa_spr *0.95 ; 
       % Xda(:,:,itime+1)=stepit(@lorenz96en,Xa_infl,dt); 

       Xda(:,:,itime+1)=stepit(@lorenz96en,Xa,dt); 

       % figure; plot(Xf(:,1)); hold on; plot(Xa(:,1)); plot(y,'o'); plot(xt(:,itime),'-k')
       % title(num2str(itime))


    else  % if mod(ti,obstep)~=0
       Xda(:,:,itime+1)=stepit(@lorenz96en,Xda(:,:,itime),dt); 
    end
end

% error = squeeze(Xda(:,10,:))-xt(:,1:astep);
% % figure; imagesc(error);colorbar

% rmse=mean(error.^2,1).^0.5;
% figure; plot(rmse); hold on; 
% line([0 astep],[obserr obserr],'color','k')
% line([0 astep],[mean(rmse(200:end)) mean(rmse(200:end))])
% text(0,0+0.2,num2str(mean(rmse(200:end))))
% set(gca,'ylim',[0 6])


% % enmn = mean(Xda, 2);  eprt = Xda - repmat(enmn,1,ensize,1); 
% % sprd = squeeze((sum(eprt.*eprt,[1 2])/ensize/nvar).^0.5);  
% % figure; plot(sprd)
%%


fstep = 30*0.2/dt;    % length of fcst steps (decided by the first number, unit:day) 


Xf=zeros(nvar,ensize,fstep);   

Xf(:,:,1)=Xda(:,:,end);

for itime=1:fstep-1
   Xf(:,:,itime+1)=stepit(@lorenz96en,Xf(:,:,itime),dt);  
end

% enmn = mean(Xf, 2);  eprt = Xf - repmat(enmn,1,ensize,1); 
% sprd = squeeze((sum(eprt.*eprt,[1 2])/ensize/nvar).^0.5);  
% figure; plot(sprd)