%RUN_2_ENSV_EXPERIMENTS Bootstrap EnSV (E3D–E4Dd), RF errors, optional MxMem for Fig 2b, optional boxplots.
%
%   Input:  data/<cfg.xfDataFile> (default matches run_1 cfg.xfOutputFile, e.g. Xf.mat)
%   Output: data/<cfg.run2OutputFile> (ESV, err1, optional MmRFerr; no Xf); optional normbox_stats.mat
%
pkgRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(pkgRoot, 'script'));
setup_paths();
cfg = config_Wu26();
[~, ~, dataDir] = project_paths();
xfFile = fullfile(dataDir, cfg.xfDataFile);
if ~isfile(xfFile)
    error(['Missing %s — run run_1_generate_Xf or set cfg.xfDataFile ', ...
        'in config_Wu26 to an existing file under data/.'], xfFile);
end
S = load(xfFile);
if ~isfield(S, 'Xf')
    error('File %s must contain variable Xf.', xfFile);
end
Xf = S.Xf;
if isfield(S, 'cfg')
    c = S.cfg;
    cfg.nvar = c.nvar;
    cfg.ensize = c.ensize;
    cfg.dt = c.dt;
    cfg.F = c.F;
end
assert(size(Xf, 1) == cfg.nvar && size(Xf, 2) == cfg.ensize, ...
    'Xf size [%d,%d,*] does not match cfg.nvar=%d, cfg.ensize=%d (%s).', ...
    size(Xf, 1), size(Xf, 2), cfg.nvar, cfg.ensize, xfFile);
global F
F = cfg.F;
nvar = cfg.nvar;
dt = cfg.dt;
ensize = cfg.ensize;
expnam = cfg.expnam;
nexp = numel(expnam);

%% --- Main block (CalnPlot-style) ---
t0 = cfg.t0;
trgt = cfg.trgt;
t = trgt + 1;   % length of the window including the initial step (step) 
t1 = t0 + 1;    % the start of the target window 
tt = t0 + trgt; % the end of the target window
t2 = tt;        % the end time of computing ESV using resulted p vector (can be larger than tt)
fcstime = t2 - t0;
trgA = cfg.trgA_start : (cfg.trgA_start + cfg.trgA_len - 1); % target area (index)
esz = cfg.esz; 
nbst = cfg.nbst;

ESV = struct();
for k = 1:nexp
    ESV.(expnam{k}) = zeros(nvar, t, nbst);
end

for ibst = 1:nbst
    p = randperm(ensize);
    p = p(1:esz);
    Xp = Xf(:, p, :);
    %--E3D
    ESV.(expnam{1})(:, :, ibst) = EnSV(Xp, trgA, t0, t0+trgt, t0+trgt, t0+trgt, 0, dt);
    if cal_scc(ESV.(expnam{1})(trgA, end, 1), ESV.(expnam{1})(trgA, end, ibst)) < 0 % check for ESV sign
        ESV.(expnam{1})(:, :, ibst) = -ESV.(expnam{1})(:, :, ibst);
    end
    %--E4D
    ESV.(expnam{2})(:, :, ibst) = EnSV(Xp, trgA, t0, t1, tt, t2, 0, dt);
    if cal_scc(ESV.(expnam{2})(trgA, end, 1), ESV.(expnam{2})(trgA, end, ibst)) < 0 % check for ESV sign
        ESV.(expnam{2})(:, :, ibst) = -ESV.(expnam{2})(:, :, ibst);
    end
    %--E4Da
    ESV0 = EnSV(Xp, trgA, t0, t1, tt, t2, 1, dt);
    ESV.(expnam{3})(:, :, ibst) = ESV0;
    if ibst==1 && sum(ESV0(trgA, :), "all") <= 0;  ESV.(expnam{3})(:, :, ibst) = -ESV0;  end   % align ESV sign at the 1st computing
    if cal_scc(ESV.(expnam{3})(trgA, end, 1), ESV.(expnam{3})(trgA, end, ibst)) < 0 % check for ESV sign for other computing
        ESV.(expnam{3})(:, :, ibst) = -ESV.(expnam{3})(:, :, ibst);
    end 
    %--E4Dt
    ESV0 = EnSV(Xp, trgA, t0, t1, tt, t2, 4, dt); 
    ESV.(expnam{4})(:, :, ibst) = ESV0;
    if ibst==1 && mean(ESV0(trgA, end)) - mean(ESV0(trgA, 1)) <= 0;  ESV.(expnam{4})(:, :, ibst) = -ESV0;  end  % align ESV sign 
    if cal_scc(ESV.(expnam{4})(trgA, end, 1), ESV.(expnam{4})(trgA, end, ibst)) < 0 % check for ESV sign
        ESV.(expnam{4})(:, :, ibst) = -ESV.(expnam{4})(:, :, ibst);
    end
    %--E4Dd
    ESV0 = EnSV(Xp, trgA, t0, t1, tt, t2, 5, dt);
    ESV.(expnam{5})(:, :, ibst) = ESV0;
    if ibst==1 && mean(ESV0(trgA, ceil(trgt/2))) - mean(ESV0(trgA, 1)) <= 0; ESV.(expnam{5})(:, :, ibst) = -ESV0;  end % align ESV sign 
    if cal_scc(ESV.(expnam{5})(trgA, end, 1), ESV.(expnam{5})(trgA, end, ibst)) < 0 % check for ESV sign
        ESV.(expnam{5})(:, :, ibst) = -ESV.(expnam{5})(:, :, ibst);
    end
end

%% Reforecast (RF): Nonlinear runs using IESV and full L96 model
IC = mean(Xf(:, :, t0), 2);
cntl = zeros(nvar, fcstime + 1);
cntl(:, 1) = IC;
for itime = 1:fcstime
    cntl(:, itime+1) = stepit(@lorenz96, cntl(:, itime), dt);
end

pert1 = struct();
err1 = struct();
for iexp = 1:nexp
    ex = expnam{iexp};
    pert1.(ex)(:, 1) = IC + mean(ESV.(ex)(:, 1, :), 3);
    for itime = 1:fcstime
        pert1.(ex)(:, itime+1) = stepit(@lorenz96, pert1.(ex)(:, itime), dt);
    end
    err1.(ex) = pert1.(ex) - cntl;
end

%% Max-norm member RF (Fig 2b MxMemNL); uses same trgA, t1:tt, IC, cntl as main block
if cfg.computeMxMemRF
    enmn = mean(Xf, 2);
    eprt = Xf - repmat(enmn, 1, ensize, 1);
    [~, Mxm] = max(sum(eprt(trgA, :, t1:tt).^2, [1, 3]));
    MmRF = zeros(nvar, fcstime + 1);
    MmRF(:, 1) = IC + eprt(:, Mxm, 1) ./ sum(eprt(:, Mxm, 1).^2).^0.5;
    for itime = 1:fcstime
        MmRF(:, itime+1) = stepit(@lorenz96, MmRF(:, itime), dt);
    end
    MmRFerr = MmRF - cntl;
end

outFile = fullfile(dataDir, cfg.run2OutputFile);
if cfg.computeMxMemRF
    save(outFile, 'ESV', 'err1', 'cntl', 'pert1', ...
        'trgA', 't0', 'trgt', 't1', 'tt', 't2', 't', 'esz', 'nbst', 'expnam', 'cfg', 'MmRFerr', '-v7.3');
else
    save(outFile, 'ESV', 'err1', 'cntl', 'pert1', ...
        'trgA', 't0', 'trgt', 't1', 'tt', 't2', 't', 'esz', 'nbst', 'expnam', 'cfg', '-v7.3');
end
fprintf('Saved %s\n', outFile);

%% --- Optional: compute many ESVs for Fig 2c boxplot ---
if cfg.runNormboxStats
    nb = cfg.normbox.nbst;
    Nrmt0 = zeros(nb, 4);
    Nrms = zeros(nb, 4);
    for ibst = 1:nb
        nloc = randi([1, nvar - 9]);
        trgAn = nloc:(nloc+9);
        p = randperm(ensize);
        p = p(1:esz);
        Xp = Xf(:, p, :);
        t0n = t0;
        t1n = t0n + 1;
        ttn = t0n + trgt;
        t2n = ttn;

        ESVt0 = EnSV(Xp, trgAn, t0n, t0n+1, ttn, t2n, 0, dt);
        ESVs = EnSV(Xp, trgAn, t0n, ttn, ttn, t2n, 0, dt);

        Nrmt0(ibst, 1) = sum(ESVs(trgAn, :).^2, 'all');
        Nrmt0(ibst, 2) = sum(ESVt0(trgAn, :).^2, 'all');

        Nrms(ibst, 1) = sum(ESVs(trgAn, end).^2, 1);
        Nrms(ibst, 2) = sum(ESVt0(trgAn, end).^2, 1);
    end

    save(fullfile(dataDir, 'boxplot_stats.mat'), 'Nrmt0', 'Nrms', 'cfg', '-v7.3');
    fprintf('Saved boxplot_stats.mat\n');
end
