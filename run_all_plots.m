%RUN_ALL_PLOTS Run all Wu26 release plotting scripts.
%
%   Pre-requisites:
%     - data/<cfg.xfDataFile> same as run_2 input (run_1 output)
%     - Fig 1 / S1 / S5 use data/<cfg.xfDataFile> only (not ResultedESVFile)
%     - data/<cfg.ResultedESVFile> (run_2 ESV/err output; used for Fig 2b / 2a / 3a / 3bc)
%     - data/<cfg.fig2cDataFile> for Fig 2c (fixed:'boxplot_stats.mat' if cfg.runNormboxStats=true; or use bundled boxplot_W26.mat)
%
%   Manual only: script/plot_Wu26.m (RF full-field; not used in paper batch).
%
pkgRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(pkgRoot, 'script'));
setup_paths();
[~, ~, dataDir] = project_paths();
cfg = config_Wu26();
plot_fig1;
plot_fig2a;
plot_fig2b;
plot_fig3aS4;
plot_fig3bc;
plot_figS1;
plot_figS5;

if isfile(fullfile(dataDir, cfg.fig2cDataFile))
    plot_fig2c;
else
    warning('Skipping Fig 2c: %s not found (set cfg.runNormboxStats=true or cfg.fig2cDataFile).', cfg.fig2cDataFile);
end

fprintf('run_all_plots finished.\n');
