% PLOT_WU26 RF spatial-temporal (full domain). Not used in paper batch; run manually if needed.
% set <pltexp> for plot different experiments
%
setup_paths();
resCfg = config_Wu26();
[~, ~, dataDir, figDir] = project_paths();
if ~exist(figDir, 'dir'), mkdir(figDir); end

res = fullfile(dataDir, resCfg.ResultedESVFile);
if ~isfile(res)
    error('Need %s (run run_2_ensv_experiments).', res);
end
S = load(res, 'err1', 'expnam', 'trgA', 't0', 't', 'trgt', 'esz', 'cfg');
err1 = S.err1;
expnam = S.expnam;
trgA = S.trgA;
t0 = S.t0;
t = S.t;
trgt = S.trgt;
esz = S.esz;
cfg = S.cfg;
nvar = cfg.nvar;

pltexp = [1 2 3 4 5]; %1: E3D; 2:E4D; 3:E4Da; 4:E4Dt ;5:E4Dd;

C = cellfun(@(f) err1.(f), expnam(pltexp), 'UniformOutput', false);
tmp = cell2mat(C);
MX = max(abs(tmp), [], 'all');
for iexp = pltexp
    expri = expnam{iexp};
    hf = figure("Position", [1000 100 350 900]);
    imagesc(err1.(expri));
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
    set(gca, 'FontSize', 18, 'LineWidth', 1.5, 'XTick',xtick, 'XTicklabel',xtick-1);
    set(hcb, 'FontSize', 17, 'LineWidth', 1.5);
    % set(gca, 'ylim', [1 40], 'ytick', 10:10:40);
    ax = gca;
    ax.YAxis.TickDirection = 'none';
    titxt = {[expri, '  NL']};
    title(titxt, 'fontsize', 20);
    xlabel('Time step');
    ylabel('Model space');
    outfile = fullfile(figDir, sprintf('A%dn%d_%s-RF_N%dI%dm%dt%d.png', trgA(1), length(trgA), expri, nvar, t0, esz, trgt));
    print(hf, '-dpng', outfile);
end

fprintf('plot_Wu26: figures written to %s\n', figDir);
