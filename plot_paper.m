

load("Xf_N80m400.mat")
load("ESV_A11_250713.mat")
global F
addpath('EnSV_da_L96')
%%
outpath='';

cexp = [ 200 171 198; 215 128 129; 
  243 172 160;   173 196 159;    166 195 230;  ]/255;
%-------------------------
lw=4.8;
%---
ensize = 400; dt = 0.01; nvar = 80; F=8;  
esz = nvar/2;     % ensemble size
t0 = 3;  trgt = 20;   %20step=1days
prd1 = 0;  prd2 = 0;  %!!!!!!!!!!!!!!!!!!!!!!!!!!!! 2025.6.1
t=trgt+1;
t1=t0+1+prd1;  tt=t0+trgt-prd2;  t2 = tt; % settings for 4D
fcstime = t2-t0;    %integration period for RF
%---
expnam={'E3D';'E4D';'E4Da';'E4Dt';'E4Dd'}; nexp=length(expnam);
%
n=11;  trgA = n:n+9; % target area
nbst=50;  %Bootstrapping times
%% Bootstrapping Calculated ESV
%{
clear ESV pert1 pert2 err1 err2
for ibst=1:nbst
  p = randperm(ensize);p=p(1:esz); 
  ESV.(expnam{1})(:,:,ibst) = EnSV(Xf(:,p,:), esz, trgA, t0, t0+trgt  ,t0+trgt ,t0+trgt, 0,dt);
  if cal_scc(ESV.(expnam{1})(trgA,end,1) , ESV.(expnam{1})(trgA,end,ibst))<0
    ESV.(expnam{1})(:,:,ibst) = -ESV.(expnam{1})(:,:,ibst) ;
  end    % plot( ESV.(exp{1})(:,end,ibst)); drawnow; hold on
  ESV.(expnam{2})(:,:,ibst) = EnSV(Xf(:,p,:), esz, trgA, t0, t1 ,tt ,t2, 0,dt);
  if cal_scc(ESV.(expnam{2})(trgA,end,1) , ESV.(expnam{2})(trgA,end,ibst))<0
    ESV.(expnam{2})(:,:,ibst) = -ESV.(expnam{2})(:,:,ibst) ;
  end  
  ESV0 = EnSV(Xf(:,p,:), esz, trgA, t0, t1 ,tt ,t2, 1,dt);
   if sum(ESV0(trgA,:),"all")<=0;   ESV.(expnam{3})(:,:,ibst) = -ESV0;
   else; ESV.(expnam{3})(:,:,ibst) = ESV0;      
   end
  ESV0 = EnSV(Xf(:,p,:), esz, trgA, t0, t1 ,tt ,t2, 4,dt);
   if mean(ESV0(trgA,end))-mean(ESV0(trgA,1))<=0;    ESV.(expnam{4})(:,:,ibst) = -ESV0;
   else; ESV.(expnam{4})(:,:,ibst) = ESV0; end
  ESV0 = EnSV(Xf(:,p,:), esz, trgA, t0, t1 ,tt ,t2, 5,dt);
   if mean(ESV0(trgA,ceil(trgt/2))) - mean(ESV0(trgA,1))<=0;  ESV.(expnam{5})(:,:,ibst) = -ESV0;
   else;  ESV.(expnam{5})(:,:,ibst) = ESV0; end
end %ibst
%-------reforecast
  IC = mean(Xf(:,:,t0),2);  cntl=zeros(nvar,fcstime+1);  cntl(:,1) = IC;  
  for itime=1:fcstime
    cntl(:,itime+1) = stepit(@lorenz96,cntl(:,itime),dt); % control run from 400-member ensemble mean
  end    
  for iexp=1:nexp
    expri=expnam{iexp};
    pert1.(expri)(:,1) = IC + mean(ESV.(expri)(:,1,:),3);
    pert2.(expri)(:,1) = IC - mean(ESV.(expri)(:,1,:),3);
    for itime=1:fcstime
     pert1.(expri)(:,itime+1) = stepit(@lorenz96,pert1.(expri)(:,itime),dt); % pert run using IESV   
     pert2.(expri)(:,itime+1) = stepit(@lorenz96,pert2.(expri)(:,itime),dt); % pert run using IESV   
    end  
    err1.(expri)(:,:)=pert1.(expri)-cntl;
    err2.(expri)(:,:)=pert2.(expri)-cntl;
  end
%*----------------------*
%}
%%
% --- plot model states
pltexp=[5 4 3];
hf=figure("Position",[2000 100 900 600]);
h(1)=plot(mean(cntl(trgA,:)),'LineWidth',lw+1,'color',[0.2 0.2 0.2]); hold on
for k=1:numel(pltexp)
    iexp = pltexp(k); expri=expnam{iexp};
% plot(mean(pert1(trgA,:,iexp)),'o','LineWidth',lw,'color',cexp(iexp,:));hold on
% plot(mean(pert2(trgA,:,iexp)),'x','LineWidth',lw,'color',cexp(iexp,:),'MarkerSize',10);
h(k+1)=plot(mean(pert1.(expri)(trgA,:)),'LineWidth',lw,'color',cexp(iexp,:),'LineStyle',':');hold on
% plot(mean(pert2.(expri)(trgA,:)),'LineWidth',lw,'color',cexp(iexp,:),'LineStyle','-.');
end
legend(h,[{'cntl'}; expnam(pltexp)],'Location','best','fontsize',18) 
set(gca,'FontSize',18,'LineWidth',1.5,'XLim',[1 trgt+1])
titxt={['N=',num2str(nvar),'; m=',num2str(esz),' trg',num2str(trgA(1)),'~',num2str(trgA(end)),'; tint=',num2str(t0),' (boo',num2str(nbst),')'];
    'Spatial average over the target area after re-forecast'};
title(titxt,'fontsize',20)
ylabel('Model states'); xlabel('Time steps (dt=0.01)')
outfile=['A',num2str(trgA(1)),'n',num2str(length(trgA)),'_'...
         'RFx_N',num2str(nvar),'I',num2str(t0),'m',num2str(esz),...
         '_t',num2str(trgt)];
% print(hf,'-dpng',[outpath,outfile,'.png'])
%% --- plot ESV itself (area mean
pltexp=[5 4 3];
hf=figure("Position",[2000 100 1000 500]);
% plot(mean(cntl(trgA,:)),'LineWidth',lw+1,'color',[0.2 0.2 0.2]); hold on
for k=1:numel(pltexp)
    iexp = pltexp(k);
    expri=expnam{iexp};
h2(k)=plot(mean(ESV.(expri)(trgA,:,:),[1 3]),'LineWidth',lw,'color',cexp(iexp,:),'LineStyle','-');hold on
% plot(mean(-ESV.(expri)(trgA,:,:),[1 3]),'LineWidth',lw,'color',cexp(iexp,:),'LineStyle','-.');
end
yline(0)
legend(h2,expnam(pltexp),'Location','best','fontsize',18) 
set(gca,'FontSize',18,'LineWidth',1.5,'XLim',[1 trgt+1])
titxt={['N=',num2str(nvar),'; m=',num2str(esz),' trg',num2str(trgA(1)),'~',num2str(trgA(end)),'; tint=',num2str(t0),' (boo',num2str(nbst),')'];
    'Targeted-spatial average of ESV'};
title(titxt,'fontsize',20)
ylabel('ESV'); xlabel('Time steps (dt=0.01)')
outfile=['A',num2str(trgA(1)),'n',num2str(length(trgA)),'_'...
         'ESV_N',num2str(nvar),'I',num2str(t0),'m',num2str(esz),...
         '_t',num2str(trgt)];
% print(hf,'-dpng',[outpath,outfile,'.png'])
%% --- plot perturbation (after RF
pltexp=3:5;
hf=figure("Position",[2000 100 1000 500]);
% plot(mean(cntl(trgA,:)),'LineWidth',lw+1,'color',[0.2 0.2 0.2]); hold on
for k=1:numel(pltexp)
    iexp = pltexp(k);
    expri=expnam{iexp};
h2(k)=plot(mean(err1.(expri)(trgA,:)),'LineWidth',lw,'color',cexp(iexp,:),'LineStyle','-');hold on
      % plot(mean(err2.(expri)(trgA,:)),'LineWidth',lw,'color',cexp(iexp,:),'LineStyle','-.');hold on
end
yline(0)
legend(h2,expnam(pltexp),'Location','best','fontsize',18) 
set(gca,'FontSize',18,'LineWidth',1.5,'XLim',[1 trgt+1])
titxt={['N=',num2str(nvar),'; m=',num2str(esz),' trg',num2str(trgA(1)),'~',num2str(trgA(end)),'; tint=',num2str(t0),' (boo',num2str(nbst),')'];
    'Targeted-spatial average of the perturbation after re-forecast'};
title(titxt,'fontsize',20)
ylabel('Pertuebation'); xlabel('Time steps (dt=0.01)')
outfile=['A',num2str(trgA(1)),'n',num2str(length(trgA)),'_'...
         'RFerr_N',num2str(nvar),'I',num2str(t0),'m',num2str(esz),...
         '_t',num2str(trgt)];
% print(hf,'-dpng',[outpath,outfile,'.png'])
