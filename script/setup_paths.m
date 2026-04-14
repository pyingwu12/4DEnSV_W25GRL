function setup_paths()
%SETUP_PATHS Add core/ to MATLAB path for this release package.
%   Lives in script/; core/ is one level up.
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, '..', 'core'));
end
