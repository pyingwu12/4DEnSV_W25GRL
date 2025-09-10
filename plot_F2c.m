% for plot boxplots of norm
%--
outpath='';
ensize = 400; dt = 0.01; nvar = 80; 
%---
load('Xf_N80m400.mat')
addpath('EnSV_da_L96')
%------ ESV start -------------------------------
esz = nvar/2;     % ensemble size
t0 = 1;  trgt = 20;   %20step=1days
tt = t0 + trgt;   t2 = tt;
prd1 = 0;  prd2 = 0;  %!!!!!!!!!!!!!!!!!!!!!!!!!!!! 2025.6.1

%--- perform ESV for many times (decided by <nbst>)
nbst=100; t=t2-t0+1;

Nrms=zeros(nbst,4); Nrmt0=zeros(nbst,4);

p_save=zeros(nbst,esz);
 
for ibst=1:nbst
  n=randi([1 nvar-9]);
  trgA = n:n+9; trgAs = trgA;
  p = randperm(ensize);p=p(1:esz);   p_save(ibst,:) = p ;
  % p=1:esz; 
  % p = p_save(ibst,:);
 
  %--- one function for both original and new 4D -- @2025.02.17
  % <t1> decides the start time of target period
  ESVt0 = EnSV(Xf(:,p,:), esz, trgA, t0, t0+1+prd1,tt-prd2 ,t2, 0,dt); %all grid
  ESVs = EnSV(Xf(:,p,:), esz, trgAs, t0, tt       ,tt ,t2, 0,dt); %<nrm&dt> do not work here
 
   %--calculate one norm number

  %--- norm magnitude 
  Nrmt0(ibst,1) = sum(ESVs(trgA,:).^2,'all');  %3D
  Nrmt0(ibst,2) = sum(ESVt0(trgA,:).^2,'all');  %4D all
  %
  Nrms(ibst,1) = sum(ESVs(trgA,end).^2,1); %3D
  Nrms(ibst,2) = sum(ESVt0(trgA,end).^2,1);  %4D all

end %for ibst=1:nbst
%% difference
cexp = [ 200 171 198; 215 128 129; 
  243 172 160;   173 196 159;    166 195 230;  ]/255;

% load('boxplot.mat')
%---
yL = Nrmt0(:,2) - Nrmt0(:,1);   % Left
yR = Nrms(:,2)   - Nrms(:,1);   % right
xtick=[1 1.3];
xL = repmat(xtick(1), size(yL));   % 
xR = repmat(xtick(2), size(yR));   % 
%--
hf = figure('Position',[2800 100 800 600]); hold on

yyaxis left
hL = boxchart(xL, yL, 'BoxWidth',0.2, 'LineWidth',2); 
hL.BoxFaceColor=cexp(2,:);
hL.MarkerColor=cexp(2,:)-0.1;
hL.WhiskerLineColor=cexp(2,:)-0.15;
hL.MarkerSize=9;
set(gca,'XTick',[1 1.37],'xticklabel',{'||E4D||_{s4D}- ||E3D||_{s4D}';'||E4D||_{s3D}- ||E3D||_{s3D}'},...
    'fontsize',25,'LineWidth',1.5,'Box','on')
ylabel('Diff. of ||.||_{s4D}');
%
yyaxis right
hR = boxchart(xR, yR, 'BoxWidth',0.2, 'LineWidth',2);  
hR.BoxFaceColor=cexp(1,:);
hR.MarkerColor=cexp(1,:)-0.1;
hR.WhiskerLineColor=cexp(1,:)-0.15;
hR.MarkerSize=9;
% legend([hL, hR], {'||ESV||_4_D','||ESV||_3_D'}, 'Location','North','FontSize',18 ,'EdgeColor',[0.5 0.5 0.5]);
ylabel('Diff. of ||.||_{s3D}')
hold off

ax = gca;
ax.YAxis(1).Color = cexp(2,:)-0.2;   % left YAxis
ax.YAxis(2).Color = cexp(1,:)-0.25; 
ax.XAxis.FontSize = 21;
ax.TickLength = [0 0];  

titxt={[' N=',num2str(nvar),';  t=',num2str(trgt),';n=',num2str(num2str(length(trgA))),...
    ';m=',num2str(esz),'; tint=',num2str(t0),' (boo',num2str(nbst),')'];'Diff. b/w ||E3D|| & ||E4D||'; };
title(titxt,'fontsize',22); 
outfile=['Diff3D4D_N',num2str(nvar),'I',num2str(t0),'m',num2str(esz),...
         '_t',num2str(trgt),'_b',num2str(nbst)];
% print(hf,'-dpng',[outpath,outfile,'.png'])
