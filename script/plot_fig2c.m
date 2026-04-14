%PLOT_FIG2C Fig 2c — difference boxplots (Nrmt0, Nrms, cfg from cfg.fig2cDataFile).
%
%   Set cfg.runNormboxStats=true in config_Wu26 and re-run run_2_ensv_experiments.
%
setup_paths();
resCfg = config_Wu26();
[~, ~, dataDir, figDir] = project_paths();
if ~exist(figDir, 'dir'), mkdir(figDir); end

nbFile = fullfile(dataDir, resCfg.fig2cDataFile);
if ~isfile(nbFile)
    error(['Missing ', nbFile, '. Set cfg.runNormboxStats=true in config_Wu26.m and run run_2_ensv_experiments, or set cfg.fig2cDataFile to a precomputed .mat.']);
end
L = load(nbFile, 'Nrmt0', 'Nrms', 'cfg');
Nrmt0 = L.Nrmt0;
Nrms = L.Nrms;
cfg = L.cfg;
%
ntrgLen = cfg.trgA_len;
cexp =   cfg.cexp ;

%% difference
yL = Nrmt0(:, 2) - Nrmt0(:, 1);
yR = Nrms(:, 2) - Nrms(:, 1);
xtick = [1 1.3];
xL = repmat(xtick(1), size(yL));
xR = repmat(xtick(2), size(yR));

hf = figure('Position', [200 100 800 600]);
hold on
yyaxis left
hL = boxchart(xL, yL, 'BoxWidth', 0.2, 'LineWidth', 2);
hL.BoxFaceColor = cexp(2, :);
hL.MarkerColor = cexp(2, :) - 0.1;
hL.WhiskerLineColor = cexp(2, :) - 0.15;
hL.MarkerSize = 9;
set(gca, 'XTick', [1 1.37], 'xticklabel', {'||E4D||_{s4D}- ||E3D||_{s4D}'; '||E4D||_{s3D}- ||E3D||_{s3D}'}, ...
    'fontsize', 25, 'LineWidth', 1.5, 'Box', 'on');
ylabel('Diff. of ||.||_{s4D}');

yyaxis right
hR = boxchart(xR, yR, 'BoxWidth', 0.2, 'LineWidth', 2);
hR.BoxFaceColor = cexp(1, :);
hR.MarkerColor = cexp(1, :) - 0.1;
hR.WhiskerLineColor = cexp(1, :) - 0.15;
hR.MarkerSize = 9;
ylabel('Diff. of ||.||_{s3D}');
hold off

ax = gca;
ax.YAxis(1).Color = cexp(2, :) - 0.2;
ax.YAxis(2).Color = cexp(1, :) - 0.25;
ax.XAxis.FontSize = 21;
ax.TickLength = [0 0];

trgt = cfg.trgt;
t0 = cfg.t0;
esz = cfg.esz;
nbst = cfg.normbox.nbst;
titxt = {[' N=', num2str(cfg.nvar), ';  t=', num2str(trgt), ';n=', num2str(ntrgLen), ...
    ';m=', num2str(esz), '; tint=', num2str(t0), ' (boo', num2str(nbst), ')']; 'Diff. b/w ||E3D|| & ||E4D||'};
title(titxt, 'fontsize', 22);
outfile = fullfile(figDir, sprintf('Diff3D4D_N%dI%dm%dt%d_b%d.png', cfg.nvar, t0, esz, trgt, nbst));
print(hf, '-dpng', outfile);
fprintf('Saved %s\n', outfile);
