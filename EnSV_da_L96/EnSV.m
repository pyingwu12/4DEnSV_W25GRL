function ESV = EnSV(Xf, esz, trgA, t0,t1,tt,t2, nrm,dt)
% the dimensions of X: (nvar, ensize, time)

% input variables:
% esz = 40;  trgA = 1:nvar; %ensemble size and targe area
% t0=1; t1=1; tt=25; t2=25;  nrm=1;
%-- t0: initial time;   tt:final time
%-- t1: start of target time period for 4D version
%-- t2: end time of calculate ESV by y=Yp
%****if t1=tt, reduce to 3D
%%
tfnl=t1:tt;  nvar = size (Xf,1);

%========Performing EnSV==========
%---initial ensemble---
Xti = Xf(:,1:esz,t0); 
Y = Xti - repmat(mean(Xti,2),1,esz);  % perturbation
Y = Y(:,1:end-1);   % perturbation, use only m-1 members
%---final ensemble---
Xtf0 = Xf(:,1:esz,tfnl); 
Z0  = Xtf0 - repmat(mean(Xtf0,2),1,esz,1);  % perturbation
Z0 = Z0(:,1:end-1,:);   % perturbation m-1 members

AZ = selectAnormG(Z0,trgA,nrm,dt); % Z=AZ; 
tmp = permute(AZ,[1 3 2]); %dimension of AZ=that of Z0:(nvar,mem,time)
Z = reshape(tmp,size(tmp,1)*size(tmp,2),size(tmp,3));

%   
B = Y'*Y;  A =Z'*Z;
% chol(A)
% try chol(A)
%     disp('Matrix is symmetric positive definite.')
% catch ME
%     disp('Matrix is not symmetric positive definite')
% end

% disp(['rank A=',num2str(rank(A))])
% disp(['rank B=',num2str(rank(B))])
% disp(['cond A=',num2str(cond(A))])
% disp(['cond (Z^T)Z=',num2str(cond(B))])
% [~,Aev] = eig(A);figure;plot(diag(Aev),'LineWidth',2); title('eigen values of A'); set(gca,'LineWidth',1.2,'FontSize',15)
% % [~,Bev] = eig(B);figure; plot(diag(Bev),'LineWidth',2); title('eigen values of B'); set(gca,'LineWidth',1.2,'FontSize',15)
% 
% D = Z*Z';  C =Z*Z';
% [~,Aev] = eig(C);figure; plot(diag(Aev),'LineWidth',2); title('eigen values of C'); set(gca,'LineWidth',1.2,'FontSize',15)
% [~,Bev] = eig(D);figure; plot(diag(Bev),'LineWidth',2); title('eigen values of D'); set(gca,'LineWidth',1.2,'FontSize',15)
% disp(['cond A=',num2str(cond(A))])
% disp(['cond ZZ^T=',num2str(cond(B))])

%%
[V, D]=eig(A,B,'chol');
% 'chol': Computes the generalized eigenvalues of A and B using the Cholesky factorization of B. 
% If A is not symmetric (Hermitian) or if B is not symmetric (Hermitian) positive definite, eig uses the QZ algorithm instead.

[~,ind] = sort(diag(D));  Vs = V(:,ind); % sort the eigenvalue
V1=squeeze(Vs(:,end));
V1=[V1; 0];
%

ESV=zeros(nvar,t2-t0+1); 
for itime = 1:t2-t0+1
  Xtmp = Xf(:,1:esz, t0+itime-1);
  Ytmp = Xtmp - repmat(mean(Xtmp,2),1,esz);  %perturbation at each time
  ESV(:,itime) = Ytmp * V1 ;
end

% end