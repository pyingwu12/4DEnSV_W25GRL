function Z = selectAnormG(Z0,trgA,nrm,dt)

% dimension of Z0:(nvar,mem,time)

[~, ~, t]=size(Z0);
Z_trgA=Z0(trgA,:,:);

if nrm == 0   
    % tmp = permute(Z0,[1 3 2]);
    % Z = reshape (tmp, n*t, m); % change the size of Z0 to (nvar*time, mem)
    Z = Z_trgA; %keep the shape to output and change the shape to (nvar*time, mem) in <EnSV.m> (2025.2.25, PY)
    
elseif nrm == 1   %differences are about 10^-15 order compared to taking spatial mean before taking ensembel mean
    % Z = squeeze(mean(Z0,1))'; % mean over the <nvar> direction and change the size of Z0 to (1*time, mem)
    Z = mean(Z_trgA,1); 
    
elseif nrm == 2
    % tmp = squeeze(mean(Z0,1));
    % dZdt=(tmp(:,2:end)-tmp(:,1:end-1))/dt;
    % Z=dZdt';
    tmp = mean(Z_trgA,1);
    dZdt=(tmp(:,:,2:end)-tmp(:,:,1:end-1))/dt;
    Z=dZdt;
elseif nrm == 3
    % tmp = squeeze(mean(Z0,1));
    % dZdt=(tmp(:,2:end)-tmp(:,1:end-1))/dt;
    % dZdt2=(dZdt(:,2:end)-dZdt(:,1:end-1))/dt;
    % Z=dZdt2';
    tmp = mean(Z_trgA,1);
    dZdt=(tmp(:,:,2:end)-tmp(:,:,1:end-1))/dt;
    dZdt2=(dZdt(:,:,2:end)-dZdt(:,:,1:end-1))/dt;
    Z=dZdt2;
    
elseif nrm == 4
     
    tmp= mean(Z_trgA,1);   
    Z=tmp-repmat(tmp(:,:,ceil(t/2)),1,1,t);
    % Z=tmp-repmat(tmp(:,:,5),1,1,t);

elseif nrm == 5

    tmp = mean(Z_trgA,1);
    dZdt=(tmp(:,:,2:end)-tmp(:,:,1:end-1))/dt;
    Z=dZdt-repmat(dZdt(:,:,ceil(t/2)),1,1,t-1);
    
elseif nrm == 6
     
    tmp= Z_trgA;   
    Z=tmp-repmat(tmp(:,:,ceil(t/2)),1,1,t);
    % Z=tmp-repmat(tmp(:,:,5),1,1,t);
end