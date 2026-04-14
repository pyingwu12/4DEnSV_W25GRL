%RUN_1_GENERATE_XF Generate Lorenz96 ensemble trajectory after ETKF DA; save Xf.
%   Optional: skip this script if data/ already has your ensemble (e.g. Xf.mat from the paper bundle)
%   and set cfg.xfDataFile in config_Wu26 before run_2_ensv_experiments.
%
pkgRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(pkgRoot, 'script'));
setup_paths();
cfg = config_Wu26();
[~, ~, dataDir] = project_paths();
if ~exist(dataDir, 'dir'), mkdir(dataDir); end

global F
F = cfg.F;

fprintf('Running main_DA: nvar=%d, ensize=%d, astep=%d ...\n', cfg.nvar, cfg.ensize, cfg.astep);
Xf = main_DA(cfg.nvar, cfg.dt, cfg.ensize, cfg.astep);
% Xf dimension: (nvar, ensize, time)

outfile = fullfile(dataDir, cfg.xfOutputFile);
save(outfile, 'Xf', 'cfg', '-v7.3');
fprintf('Saved %s\n', outfile);
