%PLOT_FIGS1 Fig S1 — member-1 Hovmöller, perturbation, x vs y.
%
setup_paths();
cfg = config_Wu26();
[~, ~, dataDir, figDir] = project_paths();
if ~exist(figDir, 'dir'), mkdir(figDir); end

xfPath = fullfile(dataDir, cfg.xfDataFile);
if ~isfile(xfPath)
    error('Need %s (run run_1_generate_Xf or set cfg.xfDataFile in config_Wu26).', xfPath);
end
S = load(xfPath);
if ~isfield(S, 'Xf')
    error('File %s must contain variable Xf.', xfPath);
end
Xf = S.Xf;
if isfield(S, 'cfg')
    cfg = S.cfg;
end

dt = cfg.dt;
nvar = cfg.nvar;
ensize = cfg.ensize;
F = cfg.F;

enmn = mean(Xf, 2);
eprt = Xf - repmat(enmn, 1, ensize, 1);

%% ---plot lorenz evolution of member 1
hf = figure("Position", [2000 100 700 500]);
imagesc(squeeze(Xf(1:80, 1, 1:200)));
xline([9.5 10.5], 'r');
xlabel(['Time steps {\itj}  (dt=', num2str(dt), ')']);
ylabel('Model space {\iti}');
title(sprintf('Model states (N%d F%d dt%g)', nvar, F, dt));
set(gca, 'xtick', 41:40:250, 'XTickLabel', arrayfun(@(x) sprintf('%d', x-1), 41:40:250, 'UniformOutput', false));
colormap(summer);
hcb = colorbar;
set(hcb, 'FontSize', 18, 'LineWidth', 2);
set(gca, 'FontSize', 18, 'LineWidth', 2);
outfile = fullfile(figDir, sprintf('F%d_N%dt%d_Lorenz_TS_mem1.png', F, nvar, dt*1000));
print(hf, '-dpng', outfile);
fprintf('Saved %s\n', outfile);

%% ---plot perturbation of member1
hf = figure("Position", [2000 100 700 500]);
plotvar = squeeze(eprt(1:80, 1, 1:200));
imagesc(plotvar);
xline([9.5 10.5], 'r');
xlabel(['Time steps {\itj}  (dt=', num2str(dt), ')']);
ylabel('Model space {\iti}');
title('Perturbations');
set(gca, 'xtick', 41:40:250, 'XTickLabel', arrayfun(@(x) sprintf('%d', x-1), 41:40:250, 'UniformOutput', false));
hcb = colorbar;
clim([-10 10]);
set(hcb, 'FontSize', 18, 'LineWidth', 2);
set(gca, 'FontSize', 18, 'LineWidth', 2);
outfile = fullfile(figDir, sprintf('F%d_N%dt%d_Pert_TS_mem1.png', F, nvar, dt*1000));
print(hf, '-dpng', outfile);
fprintf('Saved %s\n', outfile);

%% plot x and y
hf = figure("Position", [2000 100 860 400]);
plot(Xf(:, 1, 10), 'LineWidth', 4);
hold on
plot(eprt(:, 1, 10), 'LineWidth', 4);
title('x and y');
set(gca, 'FontSize', 20, 'LineWidth', 2, 'xlim', [1 80]);
xlabel('Model space');
legend('x', 'y', 'Location', 'eastoutside', 'fontsize', 20, 'box', 'off');
outfile = fullfile(figDir, 'x_and_y.png');
print(hf, '-dpng', outfile);
fprintf('Saved %s\n', outfile);
