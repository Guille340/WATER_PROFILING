% Input (general)
angles = 0:45:315; % transect angles (0 N, 90 E) [deg]
rmax = 100e3; % transect length [m]
rres = 250; % range resolution step [m]
lat = 53.9663; % Hornsea 2 (phase 2)
lon = 1.5471; % Hornsea 2 (phase 2)
period = 'spring';
prefix = 'Hornsea 2 Phase 2';

% Input (directories and files)
mainDir = ['D:\POST-DOC BATH UNI\Work\01 Existing and Planned Infrastructure\'...
    'MATLAB']; % directory of data and MATLAB libraries
subDir_temp = 'Data\WOD (Temperature, 0.25deg, Monthly)';
subDir_salt = 'Data\WOD (Salinity, 0.25deg, Monthly)';
outDir = fullfile(pwd,'CtdProfiles');

% Add Libraries
subDir_depthGrid = 'Other\Bathymetry\Depth_Grid';
subDir_depthProfiles = 'Other\Bathymetry\Depth_Profiles';
subDir_ctdGrid = 'Other\CTD\CTD_Grid';
subDir_ctdProfiles = 'Other\CTD\CTD_Profiles';
subDir_waterProfiles = 'Other\CTD\Water_Profiles';
subDir_gridManipulation = 'Other\Grid_Manipulation';
subDir_gridFiltering = 'Other\Grid_Filtering';
subDir_distanceBearing = 'Other\Distance_Bearing';
subDir_seawaterProperties = 'Other\Seawater_Properties';
addpath(genpath(fullfile(mainDir,subDir_depthGrid)))
addpath(genpath(fullfile(mainDir,subDir_depthProfiles)))
addpath(genpath(fullfile(mainDir,subDir_ctdGrid)))
addpath(genpath(fullfile(mainDir,subDir_ctdProfiles)))
addpath(genpath(fullfile(mainDir,subDir_gridManipulation)))
addpath(genpath(fullfile(mainDir,subDir_gridFiltering)))
addpath(genpath(fullfile(mainDir,subDir_distanceBearing)))
addpath(genpath(fullfile(mainDir,subDir_seawaterProperties)))

% Directories
fileDir_temp = fullfile(mainDir,subDir_temp);
fileDir_salt = fullfile(mainDir,subDir_salt);

% Processing
[startPoints,endPoints] = getTransects(lat,lon,angles,rmax);
CtdProfiles_temp = getCtdProfiles(fileDir_temp,startPoints,endPoints,...
    rres,'temperature',period,'InterpMethod','nearest');
CtdProfiles_salt = getCtdProfiles(fileDir_salt,startPoints,endPoints,...
    rres,'salinity',period,'InterpMethod','nearest');
WaterProfiles = getWaterProfiles(CtdProfiles_temp,CtdProfiles_salt);

% Plotting
plotWaterProfiles(WaterProfiles,'temperature','Prefix',prefix,...
    'OutputDir', outDir);
plotWaterProfiles(WaterProfiles,'salinity','Prefix',prefix,...
    'OutputDir', outDir);
plotWaterProfiles(WaterProfiles,'soundspeed','Prefix',prefix,...
    'OutputDir', outDir);
plotWaterProfiles(WaterProfiles,'density','Prefix',prefix,...
    'OutputDir', outDir);
plotWaterProfiles(WaterProfiles,'absorption','Prefix',prefix,...
    'OutputDir', outDir);