
% !! must usage with "plot_paper.m"

%% plot ESV temporal-spatial distribution
%
pltexp=[1 2];
C = cellfun(@(f) mean(ESV.(f),3),  expnam(pltexp),  'UniformOutput', false);
tmp = cell2mat(C); MX=max(abs(tmp),[],'all'); 
for iexp=pltexp
  expri=expnam{iexp};
  hf=figure("Position",[1000 100 350 900]);   
  imagesc(mean(ESV.(expri),3));  % imagesc(ESV.(expri)(:,:,end));
  %
  hold on
   if iexp==1   
    x1 = trgt+0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   else
    x1 = 0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   end
      plot([x1, x2, x2, x1, x1], [y1, y1, y2, y2, y1],'k-','LineWidth',1.5);

  hcb=colorbar;  clim([-MX MX]) 
  set(gca,'FontSize',18,'LineWidth',1.5); set(hcb,'FontSize',18,'LineWidth',1.5)
  ax = gca; ax.YAxis.TickDirection = 'none';
  % titxt={['  ',expri,'  ESV (trg',num2str(trgA(1)),'~',num2str(trgA(end)),')']};
  titxt={['  ',expri,'  ESV']};
  title(titxt,'fontsize',17)
  xlabel('Time step'); ylabel('Model space')
  outfile=[ 'A',num2str(trgA(1)),'n',num2str(length(trgA)),'_'...
            expri,'-TS_N',num2str(nvar),'I',num2str(t0),'m',num2str(esz), ...
          't',num2str(trgt)];
  print(hf,'-dpng',[outpath,outfile,'.png'])
end
%}
%% ---plot RF spatial-temporal
 % pltexp=[3 4 5];
 C = cellfun(@(f) err1.(f), expnam(pltexp), 'UniformOutput', false);
 tmp = cell2mat(C); MX=max(abs(tmp),[],'all'); 
for iexp=pltexp
  expri=expnam{iexp};
  hf=figure("Position",[1000 100 350 900]); 
   imagesc(err1.(expri)); hold on
   if iexp==1   
    x1 = trgt+0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   else
    x1 = 0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   end
  plot([x1, x2, x2, x1, x1], [y1, y1, y2, y2, y1],'k-','LineWidth',1.5);
  hcb=colorbar;  clim([-MX MX]) 
  set(gca,'FontSize',15,'LineWidth',1.5); set(hcb,'FontSize',15,'LineWidth',1.5)
  ax = gca; ax.YAxis.TickDirection = 'none';
  titxt={[expri,'  RF (trg',num2str(trgA(1)),'~',num2str(trgA(end)),')']};
  title(titxt,'fontsize',15)
  xlabel('Time step'); ylabel('Model space')
  outfile=[ 'A',num2str(trgA(1)),'n',num2str(length(trgA)),'_'...
           expri,'-RF_N',num2str(nvar),'I',num2str(t0),'m',num2str(esz), ...
          't',num2str(trgt)];
  % print(hf,'-dpng',[outpath,outfile,'.png'])
end
%}
%% --- plot ESV temporal-spatial distribution (only around target area)
 % pltexp=[3 4 5];
 % C = cellfun(@(f) mean(ESV.(f),3),  expnam(pltexp),  'UniformOutput', false);
 % tmp = cell2mat(C); MX=max(abs(tmp),[],'all'); 
for iexp=2
  expri=expnam{iexp};
  hf=figure("Position",[1500 200 350 280]);   
  pltend=trgA(end)+3; if pltend>nvar; pltend=nvar; end
  imagesc(1:t, trgA(1)-3: pltend, mean(ESV.(expri)( trgA(1)-3: pltend,:,: ),3) );
  % imagesc(ESV.(expri)(:,:,end));  
  hold on
   if iexp==1   
    x1 = trgt+0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   else
    x1 = 0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   end
      plot([x1, x2, x2, x1, x1], [y1, y1, y2, y2, y1],'k-','LineWidth',1.5);
  hcb=colorbar;  clim([-MX MX]) 
  set(gca,'FontSize',15,'LineWidth',1.5); set(hcb,'FontSize',15,'LineWidth',1.5)
  ax = gca; ax.YAxis.TickDirection = 'none';
  titxt={[expri,'  ESV (trg',num2str(trgA(1)),'~',num2str(trgA(end)),')']};
  title(titxt,'fontsize',15)
  xlabel('Time step'); ylabel('Model space')
  outfile=[ '_A',num2str(trgA(1)),'n',num2str(length(trgA)),'_'...
            expri,'-TS_N',num2str(nvar),'I',num2str(t0),'m',num2str(esz), ...
          't',num2str(trgt)];
  print(hf,'-dpng',[outpath,outfile,'.png'])
end
%% ---plot RF spatial-temporal  (only around target area)
 % pltexp=[3 4 5];
 % C = cellfun(@(f) err1.(f), expnam(pltexp), 'UniformOutput', false);
 % tmp = cell2mat(C); MX=max(abs(tmp),[],'all'); 
for iexp=pltexp
  expri=expnam{iexp};
  hf=figure("Position",[1500 200 350 280]); 
  imagesc(1:t, trgA(1)-3: trgA(end)+3, mean(err1.(expri)( trgA(1)-3: trgA(end)+3,:,: ),3) );
   % imagesc(err1.(expri));
   hold on
   if iexp==1   
    x1 = trgt+0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   else
    x1 = 0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   end
  plot([x1, x2, x2, x1, x1], [y1, y1, y2, y2, y1],'k-','LineWidth',1.5);
  hcb=colorbar;  clim([-MX MX]) 
  set(gca,'FontSize',15,'LineWidth',1.5); set(hcb,'FontSize',15,'LineWidth',1.5)
  ax = gca; ax.YAxis.TickDirection = 'none';
  titxt={[expri,'  RF (trg',num2str(trgA(1)),'~',num2str(trgA(end)),')']};
  title(titxt,'fontsize',15)
  xlabel('Time step'); ylabel('Model space')
  outfile=[ '_A',num2str(trgA(1)),'n',num2str(length(trgA)),'_'...
           expri,'-RF_N',num2str(nvar),'I',num2str(t0),'m',num2str(esz), ...
          't',num2str(trgt)];
  % print(hf,'-dpng',[outpath,outfile,'.png'])
end
%}
%% ---plot diff of ESV&RF spatial-temporal  (only around target area)
load("colormap\colormap_br6.mat")
 % pltexp=[3 4 5];
 % C = cellfun(@(f) err1.(f), expnam(pltexp), 'UniformOutput', false);
 % tmp = cell2mat(C); MX=max(abs(tmp),[],'all'); 
for iexp=pltexp
  expri=expnam{iexp};
  plotvar=mean(ESV.(expri),3) - err1.(expri);
  hf=figure("Position",[1500 200 350 280]); 
  imagesc(1:t, trgA(1)-3: trgA(end)+3, plotvar( trgA(1)-3: trgA(end)+3,:) );
   % imagesc(err1.(expri));
   hold on
   if iexp==1   
    x1 = trgt+0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   else
    x1 = 0.5; x2 = trgt+1.5;   y1 = trgA(1)-0.5;  y2 = trgA(end)+0.5;
   end
  plot([x1, x2, x2, x1, x1], [y1, y1, y2, y2, y1],'k-','LineWidth',1.5);
  hcb=colorbar;  clim([-0.14 0.14]) 
  colormap(colormap_br6)
  set(gca,'FontSize',15,'LineWidth',1.5); set(hcb,'FontSize',15,'LineWidth',1.5)
  ax = gca; ax.YAxis.TickDirection = 'none';
  titxt={[expri,' ESV-RF (trg',num2str(trgA(1)),'~',num2str(trgA(end)),')']};
  title(titxt,'fontsize',15)
  xlabel('Time step'); ylabel('Model space')
  outfile=[ '_A',num2str(trgA(1)),'n',num2str(length(trgA)),'_'...
           expri,'-ESVRFdiff_N',num2str(nvar),'I',num2str(t0),'m',num2str(esz), ...
          't',num2str(trgt)];
  print(hf,'-dpng',[outpath,outfile,'.png'])
end
%}
