function cfg = config_Wu26()

% CONFIG_WU26 Unified parameters for DA, EnSV, and Wu26 release figures.

% --- model and DA cycle settings (run_1_generate_Xf) ---
cfg.nvar = 80;                      % L96 state dimension
cfg.F = 8;                          % L96 forcing
cfg.dt = 0.01;                      % L96 integration step
cfg.ensize = 400;                   % L96 ensemble size (DA and free run)
cfg.astep = 520;                    % Length of DA cycle window (time step)

% --- EnSV experimental settings (run_2_ensv_experiments) ---
cfg.t0 = 1;                         % EnSV initial time (1 means t_i=0)
cfg.trgt = 20;                      % target time window length (time step)
cfg.trgA_start = 11;                % target area start (grid index) (1 means the first grid point)
cfg.trgA_len = 10;                  % target area length (grid point number)
cfg.esz = 40;                       % sub-ensemble size used for compute EnSV
cfg.nbst = 50;                      % bootstrap reps

% --- Data I/O filenames --- *paths are under data/ relative to project root
% Out filenames when execute new experiments
cfg.xfOutputFile   = 'Xf.mat';             % output of run_1_generate_Xf
cfg.run2OutputFile = 'ESV_results.mat';    % output of run_2_ensv_experiments

%--Bundled data for reproduce Wu26's figures
cfg.xfDataFile = 'Xf_W26.mat';             % Xf & cfg for <run_2_ensv_experiments> and plotting scripts (Fig 1、S1、S5)
cfg.ResultedESVFile = 'ESV_A11_W26.mat';   % EnSV results for other plots
cfg.fig2cDataFile = 'boxplot_W26.mat';     % Robustness test results (Nrmt0, Nrms) and cfg for Fig2c (use 'boxplot_stats.mat' for any new run)
%**---For a new experiment:---**
% cfg.xfDataFile = cfg.xfOutputFile;           % Xf & cfg; set as 'Xf_W26.mat' for using the same ensemble as Wu26
% cfg.ResultedESVFile = cfg.run2OutputFile;    % EnSV results for plotting
% cfg.fig2cDataFile = 'boxplot_stats.mat';     % Robustness test results

% --- Option in run_2: Calculate MxMemNL curve for Fig 2b (saved in <cfg.run2OutputFile>)
cfg.computeMxMemRF = true;          

% --- Option in run_2: Calculate robustness test for Fig 2c  ---
cfg.runNormboxStats = true;        % if true, many EnSV calls for Fig2c (saved as boxplot_stats.mat (fixed))
cfg.normbox.nbst = 100;             % bootstrap for boxplots

%--- Plot / experiment labels
cfg.expnam = {'E3D';'E4D';'E4Da';'E4Dt';'E4Dd'};  % experiment names
cfg.cexp = [ 200 171 198; 215 128 129; 243 172 160; 173 196 159; 166 195 230 ] / 255;  % plot color for each exp.

end

