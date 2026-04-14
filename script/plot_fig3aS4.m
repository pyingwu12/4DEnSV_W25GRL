%PLOT_FIG3A Fig 3a (ESV zoom) and Fig S4 (RF zoom, ESV−RF diff). Single load of run_2 results (cfg.ResultedESVFile).
% set <pltexp> for plot different experiments

setup_paths();
resCfg = config_Wu26();
[projRoot, ~, dataDir, figDir] = project_paths();
if ~exist(figDir, 'dir'), mkdir(figDir); end

res = fullfile(dataDir, resCfg.ResultedESVFile);
if ~isfile(res)
    error('Need %s (run run_2_ensv_experiments).', res);
end
S = load(res, 'ESV', 'err1', 'expnam', 'trgA', 't0', 'trgt', 't', 'esz', 'cfg');
ESV = S.ESV;
err1 = S.err1;
expnam = S.expnam;
trgA = S.trgA;
t0 = S.t0;
trgt = S.trgt;
t = S.t;
esz = S.esz;
cfg = S.cfg;
nvar = cfg.nvar;

pltexp = [1 2 3 4 5]; %1: E3D; 2:E4D; 3:E4Da; 4:E4Dt ;5:E4Dd;

C = cellfun(@(f) mean(ESV.(f), 3), expnam(pltexp), 'UniformOutput', false);
tmp = cell2mat(C);
MX = max(abs(tmp), [], 'all');

%% ESV temporal-spatial (only around target area) — Fig 3a / S4
for iexp = pltexp
    expri = expnam{iexp};
    hf = figure("Position", [1500 200 350 280]);
    pltend = trgA(end)+3;
    if pltend > nvar, pltend = nvar; end
    imagesc(1:t, trgA(1)-3:pltend, mean(ESV.(expri)(trgA(1)-3:pltend, :, :), 3));
    hold on
    if iexp == 1
        x1 = trgt+0.5; x2 = trgt+1.5; y1 = trgA(1)-0.5; y2 = trgA(end)+0.5;
    else
        x1 = 0.5; x2 = trgt+1.5; y1 = trgA(1)-0.5; y2 = trgA(end)+0.5;
    end
    plot([x1, x2, x2, x1, x1], [y1, y1, y2, y2, y1], 'k-', 'LineWidth', 1.5);
    hcb = colorbar;
    clim([-MX MX]);
    xtick=1:5:t;
    set(gca, 'FontSize', 15, 'LineWidth', 1.5, 'XTick',xtick, 'XTicklabel',xtick-1);
    set(hcb, 'FontSize', 15, 'LineWidth', 1.5);
    ax = gca;
    ax.YAxis.TickDirection = 'none';
    titxt = {[expri, '  ESV (trg', num2str(trgA(1)), '~', num2str(trgA(end)), ')']};
    title(titxt, 'fontsize', 15);
    xlabel('Time step');
    ylabel('Model space');
    % util_timestep_ticks(gca, t);
    outfile = fullfile(figDir, sprintf('_A%dn%d_%s-TS_N%dI%dm%dt%d.png', trgA(1), length(trgA), expri, nvar, t0, esz, trgt));
    print(hf, '-dpng', outfile);
end

%% RF spatial-temporal (only around target area) — Fig S4
for iexp = pltexp
    expri = expnam{iexp};
    hf = figure("Position", [1500 200 350 280]);
    imagesc(1:t, trgA(1)-3:trgA(end)+3, err1.(expri)(trgA(1)-3:trgA(end)+3, :));
    hold on
    if iexp == 1
        x1 = trgt+0.5; x2 = trgt+1.5; y1 = trgA(1)-0.5; y2 = trgA(end)+0.5;
    else
        x1 = 0.5; x2 = trgt+1.5; y1 = trgA(1)-0.5; y2 = trgA(end)+0.5;
    end
    plot([x1, x2, x2, x1, x1], [y1, y1, y2, y2, y1], 'k-', 'LineWidth', 1.5);
    hcb = colorbar;
    clim([-MX MX]);
    xtick=1:5:t;
    set(gca, 'FontSize', 15, 'LineWidth', 1.5, 'XTick',xtick, 'XTicklabel',xtick-1);
    set(hcb, 'FontSize', 15, 'LineWidth', 1.5);
    ax = gca;
    ax.YAxis.TickDirection = 'none';
    titxt = {[expri, '  RF (trg', num2str(trgA(1)), '~', num2str(trgA(end)), ')']};
    title(titxt, 'fontsize', 15);
    xlabel('Time step');
    ylabel('Model space');
    % util_timestep_ticks(gca, t);
    outfile = fullfile(figDir, sprintf('_A%dn%d_%s-RFzoom_N%dI%dm%dt%d.png', trgA(1), length(trgA), expri, nvar, t0, esz, trgt));
    print(hf, '-dpng', outfile);
end

%% ESV−RF difference — Fig S4
cmPath = fullfile(projRoot, 'colormap', 'colormap_br6.mat');
if isfile(cmPath)
    Lc = load(cmPath);
    if isfield(Lc, 'colormap_br6')
        colormap_br6 = Lc.colormap_br6;
    else
        fn = fieldnames(Lc);
        colormap_br6 = Lc.(fn{1});
    end
else
    warning('Missing %s; using diverging_br6_fallback.', cmPath);
    colormap_br6 = diverging_br6_fallback();
end

for iexp = pltexp
    expri = expnam{iexp};
    plotvar = mean(ESV.(expri), 3) - err1.(expri);
    hf = figure("Position", [1500 200 350 280]);
    imagesc(1:t, trgA(1)-3:trgA(end)+3, plotvar(trgA(1)-3:trgA(end)+3, :));
    hold on
    if iexp == 1
        x1 = trgt+0.5; x2 = trgt+1.5; y1 = trgA(1)-0.5; y2 = trgA(end)+0.5;
    else
        x1 = 0.5; x2 = trgt+1.5; y1 = trgA(1)-0.5; y2 = trgA(end)+0.5;
    end
    plot([x1, x2, x2, x1, x1], [y1, y1, y2, y2, y1], 'k-', 'LineWidth', 1.5);
    hcb = colorbar;
    clim([-0.14 0.14]);
    colormap(colormap_br6);
    xtick=1:5:t;
    set(gca, 'FontSize', 15, 'LineWidth', 1.5, 'XTick',xtick, 'XTicklabel',xtick-1);
    set(hcb, 'FontSize', 15, 'LineWidth', 1.5);
    ax = gca;
    ax.YAxis.TickDirection = 'none';
    titxt = {[expri, ' ESV-RF (trg', num2str(trgA(1)), '~', num2str(trgA(end)), ')']};
    title(titxt, 'fontsize', 15);
    xlabel('Time step');
    ylabel('Model space');
    % util_timestep_ticks(gca, t);
    outfile = fullfile(figDir, sprintf('_A%dn%d_%s-ESVRFdiff_N%dI%dm%dt%d.png', trgA(1), length(trgA), expri, nvar, t0, esz, trgt));
    print(hf, '-dpng', outfile);
end

fprintf('plot_fig3a: figures written to %s\n', figDir);

function cm = diverging_br6_fallback()
n = 128;
r = [linspace(0.1, 1, n)', linspace(0.2, 1, n)', ones(n, 1)];
b = [ones(n, 1), linspace(1, 0.1, n)', linspace(1, 0.2, n)'];
cm = [flipud(b); r];
end
