%PLOT_FIG1 Fig 1 — layout aligned with PaperR1_plot_spatialmean "without plot perturbation TS" (5×3).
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

nvar = cfg.nvar;
dt = cfg.dt;
t0 = cfg.t0;
trgt = cfg.trgt;
n = 44; trgA = n:n+9;
tfnl = t0:t0 + trgt;
t = length(tfnl);

col = [255 214 107; 128 216 195; 77 168 218]/255;
lw = 3.5;

pltmem = [68 76 144];

hf = figure("Position", [2000 10 1000 900]);
tiledlayout(5, 3, 'TileSpacing', 'loose', 'Padding', 'tight');

for i0 = 1:3
    member = pltmem(i0);

    prtm = squeeze(mean(Xf(trgA, member, tfnl) - mean(Xf(trgA, :, tfnl), 2), 1));
    memm = squeeze(mean(Xf(trgA, member, tfnl), 1));

    % Row 1 — Base states (same as PaperR1 without)
    nexttile(i0);
    plot(squeeze(mean(Xf(trgA, :, tfnl), [1 2])), 'LineWidth', lw, 'Color', 'k');
    hold on
    plot(memm, 'Color', col(i0,:), 'LineWidth', lw);
    hold on
    title(sprintf('Member %c', 'A' + i0 - 1));
    if i0 == 1, ylabel('Base states'); end
    set(gca, 'YLim', [1.4 2.05], 'Box', 'on', 'xlim', [1 t], 'XTick', 1:5:t, 'XTickLabel', '');
    if i0 ~= 1, set(gca, 'yticklabel', ''); end

    % Row 2 — perturbation area mean
    nexttile(i0+3);
    yline(0);
    hold on
    plot(prtm, 'Color', col(i0,:), 'LineWidth', lw);
    hold on
    yp = (prtm + abs(prtm))/2;
    yn = (prtm - abs(prtm))/2;
    area(tfnl, yp, 'FaceColor', col(i0,:), 'EdgeColor', col(i0,:), 'FaceAlpha', 0.5);
    area(tfnl, yn, 'FaceColor', col(i0,:), 'EdgeColor', col(i0,:), 'FaceAlpha', 0.5);
    if i0 == 1, ylabel('$\mathbf{\widetilde{y}^j}$', 'Interpreter', 'latex'); end
    set(gca, 'YLim', [-0.18 0.16], 'Box', 'on', 'xlim', [1 t], 'XTick', 1:5:t, 'XTickLabel', '');
    if i0 ~= 1, set(gca, 'yticklabel', ''); end

    % Row 3
    nexttile(i0+6);
    yline(0);
    hold on
    pltvar = prtm - prtm(ceil(t/2));
    plot(pltvar, 'linewidth', lw, 'color', col(i0,:));
    yp = (pltvar + abs(pltvar))/2;
    yn = (pltvar - abs(pltvar))/2;
    area(tfnl, yp, 'FaceColor', col(i0,:), 'EdgeColor', col(i0,:), 'FaceAlpha', 0.5);
    area(tfnl, yn, 'FaceColor', col(i0,:), 'EdgeColor', col(i0,:), 'FaceAlpha', 0.5);
    if i0 == 1, ylabel('$\mathbf{\widetilde{y}^j - \widetilde{y}^{j_c}}$', 'Interpreter', 'latex'); end
    set(gca, 'YLim', [-0.2 0.11], 'Box', 'on', 'xlim', [1 t], 'XTick', 1:5:t, 'XTickLabel', '');
    if i0 ~= 1, set(gca, 'yticklabel', ''); end

    % Row 4
    nexttile(i0+9);
    yline(0);
    hold on
    pltvar = (prtm(2:end)-prtm(1:end-1))/dt;
    plot(2:t, pltvar, 'linewidth', lw, 'color', col(i0,:));
    yp = (pltvar + abs(pltvar))/2;
    yn = (pltvar - abs(pltvar))/2;
    area(2:t, yp, 'FaceColor', col(i0,:), 'EdgeColor', col(i0,:), 'FaceAlpha', 0.5);
    area(2:t, yn, 'FaceColor', col(i0,:), 'EdgeColor', col(i0,:), 'FaceAlpha', 0.5);
    if i0 == 1, ylabel('$\mathbf{\ddot{y}^j}$', 'Interpreter', 'latex'); end
    set(gca, 'YLim', [-2 2], 'Box', 'on', 'xlim', [1 t], 'XTick', 1:5:t, 'XTickLabel', '');
    if i0 ~= 1, set(gca, 'yticklabel', ''); end

    % Row 5 — only row with x tick labels (0-based step indices)
    nexttile(i0+12);
    yline(0);
    hold on
    tmp = (prtm(2:end)-prtm(1:end-1))/dt;
    pltvar = tmp - tmp(ceil(t/2));
    plot(2:t, pltvar, 'linewidth', lw, 'color', col(i0,:));
    yp = (pltvar + abs(pltvar))/2;
    yn = (pltvar - abs(pltvar))/2;
    area(2:t, yp, 'FaceColor', col(i0,:), 'EdgeColor', col(i0,:), 'FaceAlpha', 0.5);
    area(2:t, yn, 'FaceColor', col(i0,:), 'EdgeColor', col(i0,:), 'FaceAlpha', 0.5);
    if i0 == 1, ylabel('$\mathbf{\ddot{y}^j - \ddot{y}^{j_c}}$', 'Interpreter', 'latex'); end
    tk = 6:5:t;
    set(gca, 'YLim', [-1 2.1], 'Box', 'on', 'xlim', [1 t], 'XTick', tk, ...
        'XTickLabel', arrayfun(@(k) sprintf('%d', k-1), tk, 'UniformOutput', false));
    xlabel('Time step');
    if i0 ~= 1, set(gca, 'yticklabel', ''); end
end

set(findobj(gcf, 'type', 'axes'), 'FontSize', 17, 'LineWidth', 1.1);
outfile = fullfile(figDir, 'Fig1_ExampleofNorm.png');
try
    print(hf, '-dpng', outfile);
    fprintf('Saved %s\n', outfile);
catch ME
    warning('%s', ME.message);
end
