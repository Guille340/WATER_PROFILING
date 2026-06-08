% Input (general)
angles = 0:45:315; % transect angles (0 N, 90 E) [deg]
rmax = 100e3; % transect length [m]
rres = 250; % range resolution step [m]
lat = 53.9663; % Hornsea 2 (phase 2)
lon = 1.5471; % Hornsea 2 (phase 2)
period = 'spring';
prefix = 'Hornsea 2 Phase 2';
gridDepth = 10; % depth for the CTD grid (m)
gridLims = [-1 0 -1 0];

% Input (directories and files)
tempDir = 'C:\Program Files\CMST Software\AcTUP v2.2L\AcTUP\Databases\CTD\Temperature (0.25 deg)';
saltDir = 'C:\Program Files\CMST Software\AcTUP v2.2L\AcTUP\Databases\CTD\Salinity (0.25 deg)';

% Input (libraries)
libDir = 'C:\Program Files\CMST Software\AcTUP v2.2L\AcTUP\Source\Libs\';
subDir_depthGrid = 'Bathymetry\Depth_Grid';
subDir_depthProfiles = 'Bathymetry\Depth_Profiles';
subDir_ctdGrid = 'Water\CTD_Grid';
subDir_ctdProfiles = 'Water\CTD_Profiles';
subDir_hapGrid = 'Water\HAP_Grid';
subDir_hapProfiles = 'Water\HAP_Profiles';
subDir_gridManipulation = 'Grid_Manipulation';
subDir_gridFiltering = 'Grid_Filtering';
subDir_distanceBearing = 'Distance_Bearing';
subDir_seawaterProperties = 'Seawater_Properties';

% Add libraries
addpath(genpath(fullfile(libDir,subDir_depthGrid)))
addpath(genpath(fullfile(libDir,subDir_depthProfiles)))
addpath(genpath(fullfile(libDir,subDir_ctdGrid)))
addpath(genpath(fullfile(libDir,subDir_ctdProfiles)))
addpath(genpath(fullfile(libDir,subDir_hapGrid)))
addpath(genpath(fullfile(libDir,subDir_hapProfiles)))
addpath(genpath(fullfile(libDir,subDir_gridManipulation)))
addpath(genpath(fullfile(libDir,subDir_gridFiltering)))
addpath(genpath(fullfile(libDir,subDir_distanceBearing)))
addpath(genpath(fullfile(libDir,subDir_seawaterProperties)))

% Create output directory
parentDir = fileparts(mfilename('fullpath'));
outDir = fullfile(parentDir, 'Figures');
[~,~] = mkdir(outDir);

% Processing
[startPoints,endPoints] = getTransects(lat,lon,angles,rmax);
CtdProfiles = getCtdProfiles(tempDir, saltDir, startPoints, endPoints,...
    rres, period, 'InterpMethod','nearest');
HapProfiles = getHapProfiles(CtdProfiles);

% Plotting (grids)
% plotHapGrid(HapProfiles, 'soundspeed', tempDir, saltDir, 'Prefix', prefix,...
%     'OutputDir', outDir, 'GridDepth', gridDepth, 'Transects', true);
% plotHapGrid(HapProfiles, 'density', tempDir, saltDir, 'Prefix', prefix,...
%     'OutputDir', outDir, 'GridDepth', gridDepth, 'Transects', true);
% plotHapGrid(HapProfiles, 'absorption', tempDir, saltDir, 'Prefix', prefix,...
%     'OutputDir', outDir, 'GridDepth', gridDepth, 'Transects', true);

% Plotting (profiles)
plotHapProfiles(HapProfiles, 'soundspeed', 'Prefix', prefix,...
    'OutputDir', outDir);
plotHapProfiles(HapProfiles, 'density', 'Prefix', prefix,...
    'OutputDir', outDir);
plotHapProfiles(HapProfiles, 'absorption', 'Prefix', prefix,...
    'OutputDir', outDir);