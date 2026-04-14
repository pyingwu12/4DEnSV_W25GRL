function ESV = EnSV(Xf, trgA, t0,t1,tt,t2, nrm,dt)
% reference: Wu et al. 2026 (GRL)

%---input variables 
% Xf(nvar, ensize, time): ensemble trajectories
% esz:  ensemble size for EnSV
% trgA: targe area
%---------------------
% The time settings is "t0---t1+++tt---t2", where period "t1+++tt" is acounted to be maximized
%-- t0: initial time
%-- t1: start of target time period for 4D version
%-- tt: final time
%-- t2: end time of calculate ESV by y=Yp
%****if t1=tt, reduce to 3D
%---------------------
% nrm: norm setting (0:|.|_s; 1:|.|_a; 4:|.|_t; 5:|.|_d, see 3.2 Norm choices in Wu26)
% dt: L96 integration step
%%
tfnl=t1:tt;  [nvar,esz] = size (Xf,[1 2]); 

%========Performing EnSV==========
%---initial ensemble---
Xti = Xf(:,:,t0); 
Y = Xti - repmat(mean(Xti,2),1,esz);  % perturbation
Y = Y(:,1:end-1);   % perturbation, use only m-1 members
%---final ensemble---
Xtf0 = Xf(:,:,tfnl); 
Z0  = Xtf0 - repmat(mean(Xtf0,2),1,esz,1);  % perturbation
Z0 = Z0(:,1:end-1,:);   % perturbation m-1 members

%---selection operator and norm
AZ = selectAnormG(Z0,trgA,nrm,dt);  % selection operator 
tmp = permute(AZ,[1 3 2]);          % Dimension of AZ=that of Z0:(nvar,mem,time)
Z = reshape(tmp,size(tmp,1)*size(tmp,2),size(tmp,3));
%
B = Y'*Y;  A =Z'*Z;  %(Y^0)^T(G^0)(Y^0) and (Z^T)GZ in Eq. (12) of Wu26
%%
[V, D]=eig(A,B,'chol'); %generalized eigenvalue problem
[~,ind] = sort(diag(D));  Vs = V(:,ind); % sort the eigenvalue
V1=squeeze(Vs(:,end));
V1=[V1; 0]; % the first eigenvector

% calculate ESV by y=Yp
ESV=zeros(nvar,t2-t0+1); 
for itime = 1:t2-t0+1
  Xtmp = Xf(:,:, t0+itime-1);
  Ytmp = Xtmp - repmat(mean(Xtmp,2),1,esz);  %perturbation at each time
  ESV(:,itime) = Ytmp * V1 ;
end

