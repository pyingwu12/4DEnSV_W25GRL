%PLOT_FIG2B Fig 2b — |z| / norm curves from main run_2 output (E3D/E4D ESV & err1; optional MxMem).
% set <pltexp> for plot different experiments
setup_paths();
resCfg = config_Wu26();
[~, ~, dataDir, figDir] = project_paths();
if ~exist(figDir, 'dir'), mkdir(figDir); end

resFile = fullfile(dataDir, resCfg.ResultedESVFile);
if ~isfile(resFile)
    error('Need %s (run run_2_ensv_experiments).', resFile);
end
L = load(resFile);
req = {'ESV', 'err1', 'trgA', 't0', 'trgt', 't', 'nbst', 'cfg'};
for k = 1:numel(req)
    if ~isfield(L, req{k})
        error('%s must contain variable %s.', resFile, req{k});
    end
end
ESV = L.ESV;
err1 = L.err1;
trgA = L.trgA;
t0 = L.t0;
trgt = L.trgt;
t = L.t;
nbst = L.nbst;
cfg = L.cfg;
dt = cfg.dt;

hasMx = isfield(L, 'MmRFerr') && ~isempty(L.MmRFerr);
if hasMx
    MmRFerr = L.MmRFerr;
end

expnam = cfg.expnam;
cexp = cfg.cexp;
pltexp = [1 2]; %1: E3D; 2:E4D; 3:E4Da; 4:E4Dt ;5:E4Dd;
nrm = 0; % 0: compute norm |.|_s

for iexp = pltexp
    expri = expnam{iexp};
    esvbstmean.(expri) = mean(ESV.(expri), 3);
    tmp = reshape(esvbstmean.(expri), cfg.nvar, 1, t);
    AESV = selectAnormG(tmp, trgA, nrm, dt);
    if size(AESV, 3) == t - 1, AESV(:, :, t) = NaN; end
    ESVmnrm0.(expri) = squeeze(sum(AESV.^2, [1, 2]))';

    tmp = reshape(err1.(expri), cfg.nvar, 1, t);
    AESV = selectAnormG(tmp, trgA, nrm, dt);
    if size(AESV, 3) == t - 1, AESV(:, :, t) = NaN; end
    RFnrm0.(expri) = squeeze(sum(AESV.^2, [1, 2]))';
end

lw = 5.5;
hf = figure("Position", [2000 100 800 600]);
hold on
if hasMx
    tmp = reshape(MmRFerr, cfg.nvar, 1, t);
    AESV = selectAnormG(tmp, trgA, nrm, dt);
    if size(AESV, 3) == t - 1, AESV(:, :, t) = NaN; end
    Mmnrm0 = squeeze(sum(AESV.^2, [1, 2]))';
    plot(Mmnrm0, 'LineWidth', lw+0.5, 'color', [0.65 0.65 0.7], 'LineStyle', '-.');
end
for iexp = pltexp
    expri = expnam{iexp};
    plot(ESVmnrm0.(expri), 'LineWidth', lw, 'color', cexp(iexp, :));
    plot(RFnrm0.(expri), 'LineWidth', lw, 'color', cexp(iexp, :) - 0.15, 'LineStyle', ':');
end
if hasMx
    legend('MxMemNL', 'E3D-ESV', 'E3D-NL', 'E4D-ESV', 'E4D-NL', 'Location', 'northwest', 'fontsize', 23, 'box', 'off');
else
    legend('E3D-ESV', 'E3D-NL', 'E4D-ESV', 'E4D-NL', 'Location', 'northwest', 'fontsize', 23, 'box', 'off');
end
ylabel('||ESV||_s');
xlabel('Time steps (dt=0.01)');
xtick=1:5:t;
set(gca, 'FontSize', 27, 'LineWidth', 1.5, 'XLim', [1 t], 'XTick',xtick, 'XTicklabel',xtick-1, 'Box','on');

titxt = {['N=', num2str(cfg.nvar), '; m=', num2str(cfg.esz), ' trg', num2str(trgA(1)), '~', num2str(trgA(end)), ...
    '; tint=', num2str(t0), ' (boo', num2str(nbst), ')']; 'Norm-s'};
title(titxt, 'fontsize', 24);
outfile = fullfile(figDir, sprintf('A%dn%d_Nrm0_N%dI%dm%dt%d.png', trgA(1), length(trgA), cfg.nvar, t0, cfg.esz, trgt));
print(hf, '-dpng', outfile);
fprintf('Saved %s\n', outfile);
