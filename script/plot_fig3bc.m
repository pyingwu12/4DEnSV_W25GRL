%PLOT_FIG3BC Fig 3b — regional mean of re-forecast perturbation (err1); Fig 3c — model states after RF.
% set <pltexp> for plot different experiments

setup_paths();
resCfg = config_Wu26();
[~, ~, dataDir, figDir] = project_paths();
if ~exist(figDir, 'dir'), mkdir(figDir); end

res = fullfile(dataDir, resCfg.ResultedESVFile);
if ~isfile(res)
    error('Need %s (run run_2_ensv_experiments).', res);
end
L = load(res, 'err1', 'cntl', 'pert1', 'trgA', 't0', 'trgt','t', 'esz', 'nbst', 'expnam', 'cfg');
err1 = L.err1;
cntl = L.cntl;
pert1 = L.pert1;
trgA = L.trgA;
t0 = L.t0;
t = L.t;
trgt = L.trgt;
esz = L.esz;
nbst = L.nbst;
expnam = L.expnam;
cfg = L.cfg;
nvar = cfg.nvar;

cexp = cfg.cexp;
lw = 4.8;

%% --- plot model states (Fig 3c)
pltexp = [5 4 3]; %1: E3D; 2:E4D; 3:E4Da; 4:E4Dt ;5:E4Dd;

hf = figure("Position", [2000 100 1000 500]);
h = gobjects(1, numel(pltexp)+1);
h(1) = plot(mean(cntl(trgA, :)), 'LineWidth', lw+1, 'color', [0.2 0.2 0.2]);
hold on
for k = 1:numel(pltexp)
    iexp = pltexp(k);
    expri = expnam{iexp};
    h(k+1) = plot(mean(pert1.(expri)(trgA, :)), 'LineWidth', lw, 'color', cexp(iexp, :), 'LineStyle', ':');
    hold on
end
legend(h([1 4 3 2]), [{'cntl'}; expnam([3 4 5])], 'Location', 'best', 'fontsize', 18);
xtick=3:2:t;
set(gca, 'FontSize', 18, 'LineWidth', 1.5, 'XLim', [1 t], 'XTick',xtick, 'XTicklabel',xtick-1);
titxt = {['N=', num2str(nvar), '; m=', num2str(esz), ' trg', num2str(trgA(1)), '~', num2str(trgA(end)), ...
    '; tint=', num2str(t0), ' (boo', num2str(nbst), ')']; 'Spatial average over the target area after re-forecast'};
title(titxt, 'fontsize', 20);
ylabel('Model states');
xlabel('Time steps (dt=0.01)');
outfile = fullfile(figDir, sprintf('A%dn%d_RFx_N%dI%dm%dt%d.png', trgA(1), length(trgA), nvar, t0, esz, trgt));
print(hf, '-dpng', outfile);
fprintf('Saved %s\n', outfile);

%% --- Fig 3b: regional mean of perturbation after re-forecast (err1)
pltexp = [5 4 3]; %1: E3D; 2:E4D; 3:E4Da; 4:E4Dt ;5:E4Dd;
hf = figure("Position", [2000 100 1000 500]);
h2 = gobjects(1, numel(pltexp));
for k = 1:numel(pltexp)
    iexp = pltexp(k);
    expri = expnam{iexp};
    h2(k) = plot(mean(err1.(expri)(trgA, :)), 'LineWidth', lw, 'color', cexp(iexp, :), 'LineStyle', '-');
    hold on
end
yline(0);
legend([h2(3) h2(2) h2(1)], expnam([3 4 5]), 'Location', 'best', 'fontsize', 18);
xtick=3:2:t;
set(gca, 'FontSize', 18, 'LineWidth', 1.5, 'XLim', [1 t], 'XTick',xtick, 'XTicklabel',xtick-1);
titxt = {['N=', num2str(nvar), '; m=', num2str(esz), ' trg', num2str(trgA(1)), '~', num2str(trgA(end)), ...
    '; tint=', num2str(t0), ' (boo', num2str(nbst), ')']; 'Regional average of the perturbation after re-forecast'};
title(titxt, 'fontsize', 20);
ylabel('Perturbation');
xlabel('Time steps (dt=0.01)');
outfile = fullfile(figDir, sprintf('A%dn%d_RFerr_N%dI%dm%dt%d.png', trgA(1), length(trgA), nvar, t0, esz, trgt));
print(hf, '-dpng', outfile);
fprintf('Saved %s\n', outfile);
