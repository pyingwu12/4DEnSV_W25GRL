function [projRoot, corePath, dataDir, figDir] = project_paths()
%PROJECT_PATHS Return standard directories for this package.
%   Caller lives in script/; package root is the parent of script/.
thisDir = fileparts(mfilename('fullpath'));
projRoot = fileparts(thisDir);
corePath = fullfile(projRoot, 'core');
dataDir = fullfile(projRoot, 'data');
figDir = fullfile(projRoot, 'figures');
end
