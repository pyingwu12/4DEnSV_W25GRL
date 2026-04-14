function Z = selectAnormG(Z0,trgA,nrm,dt)

% dimension of Z0:(nvar,mem,time)

[~, ~, t]=size(Z0);
Z_trgA=Z0(trgA,:,:);

if nrm == 0       % all grids (E3D, E4D) norm |.|_s
    Z = Z_trgA; 
    
elseif nrm == 1   % area mean (E4Da) norm |.|_a
    Z = mean(Z_trgA,1); 
    
elseif nrm == 2   % first derivative of area mean 
    tmp = mean(Z_trgA,1);
    dZdt=(tmp(:,:,2:end)-tmp(:,:,1:end-1))/dt;
    Z=dZdt;

elseif nrm == 3   % second derivative of area mean
    tmp = mean(Z_trgA,1);
    dZdt=(tmp(:,:,2:end)-tmp(:,:,1:end-1))/dt;
    dZdt2=(dZdt(:,:,2:end)-dZdt(:,:,1:end-1))/dt;
    Z=dZdt2;
    
elseif nrm == 4   % E4Dt   norm |.|_t
    tmp= mean(Z_trgA,1);   
    Z=tmp-repmat(tmp(:,:,ceil(t/2)),1,1,t);

elseif nrm == 5   % E4Dd norm |.|_d
    tmp = mean(Z_trgA,1);
    dZdt=(tmp(:,:,2:end)-tmp(:,:,1:end-1))/dt;
    Z=dZdt-repmat(dZdt(:,:,ceil(t/2)),1,1,t-1);
    
end
