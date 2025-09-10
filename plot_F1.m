
% plot figure 1 for paper

load('Xf_N80m400.mat')
%%
 dt = 0.01; nvar = 80; 
esz = nvar;     % ensemble size
t0 = 1;  trgt = 20;   %20step=1days
t1=t0;
tt = t0 + trgt;   t2 = tt;
prd1 = 0;  prd2 = 0;  %!!!!!!!!!!!!!!!!!!!!!!!!!!!! 2025.6.1
n=44;
trgA = n:n+9; 
tfnl=t1:tt;  
Xti = Xf(:,1:esz,t0); 

Xtf0 = Xf(:,1:esz,tfnl); 
Z0  = Xtf0 - repmat(mean(Xtf0,2),1,esz,1);  % perturbation
Z0 = Z0(:,1:end-1,:);   % perturbation m-1 members
[~, ~, t]=size(Z0);
 
Z_trgA=Z0(trgA,:,:);
Z = mean(Z_trgA,1); 
%---
% pltmem=[14 26 16 25 31 1]; % pltmem=[16 31 1 19]; % pltmem=[8 9 10 12 15
% 17]; % pltmem=[7 9 1];
col=[255 214 107; 128 216 195; 77 168 218]/255;
lw=4.5; 
pltmem=[8 17 10];
hf=figure("Position",[2000 75 1000 900]);
%
tile = tiledlayout(2,2, 'TileSpacing', 'loose', 'Padding', 'tight');
% subplot(2,2,1); 
nexttile; yline(0); hold on
for i0=1:numel(pltmem)
  i=pltmem(i0);  
  pltvar=squeeze(Z(:,i,:));
  plot(pltvar,'linewidth',lw,'color',col(i0,:))
  % text(1.5,pltvar(1),num2str(i),"FontSize",15)
  nrm=sum(pltvar.^2);
  % text(10,pltvar(10),num2str(nrm))
end
  set(gca,'Box','on','xlim',[1 t]); 
  ylabel('$\mathbf{\widetilde{y}^j}$','Interpreter','latex')
  title('Spatial average: ||z||_a'); xlabel('Time step') 

%
% subplot(2,2,2); 
nexttile; yline(0); hold on
for i0=1:numel(pltmem)
  i=pltmem(i0);
  tmp=squeeze(Z(:,i,:));
  pltvar=tmp-tmp(ceil(t/2));
  plot(pltvar,'linewidth',lw,'color',col(i0,:))
  % text(0.5,pltvar(1),num2str(i))
  nrm=sum(pltvar.^2);
  % text(21,pltvar(end),num2str(nrm))
end
  set(gca,'Box','on','xlim',[1 t])
  ylabel('$\mathbf{\widetilde{y}^j - \widetilde{y}^{j_c}}$', 'Interpreter', 'latex') 
  title('Trend: ||z||_t'); xlabel('Time step')

%
% subplot(2,2,3);
nexttile; yline(0); hold on
for i0=1:numel(pltmem)
    i=pltmem(i0);
  tmp=squeeze(Z(:,i,:));
  pltvar=(tmp(2:end)-tmp(1:end-1))/dt;
    plot(pltvar,'linewidth',lw,'color',col(i0,:))
  % text(0.5,pltvar(1),num2str(i))
  nrm=sum(pltvar.^2);
  % text(20,pltvar(end),num2str(nrm))
end
  set(gca,'Box','on','xlim',[1 t])
   ylabel('$\mathbf{\ddot{y}^j}$','Interpreter','latex')
  title('Derivative: Equivalent ||z||_t'); xlabel('Time step')
%
% subplot(2,2,4);
nexttile; yline(0); hold on
for i0=1:numel(pltmem)
    i=pltmem(i0);
  tmp=squeeze(Z(:,i,:));
  tmp2=(tmp(2:end)-tmp(1:end-1))/dt;
  pltvar=tmp2-tmp2(ceil(t/2));
  plot(pltvar,'linewidth',lw,'color',col(i0,:))
  % text(0.5,pltvar(1),num2str(i))
  nrm=sum(pltvar.^2);
  % text(20,pltvar(end),num2str(nrm))
end
  set(gca,'Box','on','xlim',[1 t])
  ylabel('$\mathbf{\ddot{y}^j - \ddot{y}^{j_c}}$', 'Interpreter', 'latex') 
  title('Trend of Derivative: ||z||_d'); xlabel('Time step')

set(findobj(gcf,'type','axes'),'FontSize',20, 'LineWidth', 1.6);


% outpath='Figure/250616paper/';
% outfile='_ExampleofNorm';
% print(hf,'-dpng',[outpath,outfile,'.png'])