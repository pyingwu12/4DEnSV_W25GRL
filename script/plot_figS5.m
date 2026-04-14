%PLOT_FIGS5 Fig S5 — ensemble spread (target-area Hovmöller).
%   Reads data/<cfg.xfDataFile> (Xf and cfg), same as plot_fig1 / plot_figS1.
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

t0 = cfg.t0;
trgt = cfg.trgt;
trgA = cfg.trgA_start : (cfg.trgA_start + cfg.trgA_len - 1);
t = trgt + 1;
nvar = cfg.nvar;
ensize = cfg.ensize;

Xtrg = Xf(:, :, t0:t0+trgt);
spread = squeeze(sum((Xtrg - repmat(mean(Xtrg, 2), 1, ensize, 1)).^2, 2) / ensize).^0.5;
plotvar = spread;
hf = figure("Position", [1500 200 350 280]);
pltend = trgA(end)+3;
if pltend > nvar, pltend = nvar; end
imagesc(1:t, trgA(1)-3:pltend, plotvar(trgA(1)-3:pltend, :));
hold on
x1 = 0.5; x2 = trgt+1.5; y1 = trgA(1)-0.5; y2 = trgA(end)+0.5;
plot([x1, x2, x2, x1, x1], [y1, y1, y2, y2, y1], 'k-', 'LineWidth', 1.5);
hcb = colorbar;
xtick=1:5:t;
set(gca, 'FontSize', 15, 'LineWidth', 1.5, 'XTick',xtick, 'XTicklabel',xtick-1);
set(hcb, 'FontSize', 15, 'LineWidth', 1.5);
ax = gca;
ax.YAxis.TickDirection = 'none';
titxt = 'Ensemble Spread';
title(titxt, 'fontsize', 15);
xlabel('Time step');
ylabel('Model space');
outfile = fullfile(figDir, sprintf('A%dn%d_Spread_N%dI%dt%d.png', trgA(1), length(trgA), nvar, t0, trgt));
print(hf, '-dpng', outfile);

fprintf('plot_figS5: figures written to %s\n', figDir);
