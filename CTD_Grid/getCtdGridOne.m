%  [x,y,z,t,Q] = getCtdGridOne(gridLims,varargin)
%
%  DESCRIPTION
%  Returns the salinity/temperature grid Q and the vector of longitudes X,
%  latitudes Y, and depths Y for the selected horizontal limits GRIDLIMS.
%  The data is extracted from a World Ocean Atlas (WOA) netcdf (*.nc) grid
%  of temperature/salinity, located in the absolute path FILEPATH.
% 
%  The WOA CTD datasets are available at NOAA WOA's website. The supported 
%  files are listed below.
%
%  Supported CTD Files
%  - WOA 2009: files with naming format '<MEASURE>_<PERIOD>_<RESOLUTION>deg.nc'.
%    MEASURE = temperature, salinity; PERIOD = annual, monthly, seasonal;
%    RESOLUTION = 1, 5.
%  - WOA 2013: files with naming format 'woa13_decav_<MEASURE><PERIOD>_
%    <RESOLUTION>v2.nc'. MEASURE = t, s; PERIOD = 0 (annual), 1-12 (jan-dec),
%    13-16 (winter-fall), RESOLUTION = 04 (0.25deg), 01 (1deg), 5d (5deg).
%  - WOA 2018: files with naming format 'woa18_decav_<MEASURE><PERIOD>_
%    <RESOLUTION>.nc'. MEASURE = t, s; PERIOD = 0 (annual), 1-12 (jan-dec),
%    13-16 (winter-fall), RESOLUTION = 04 (0.25deg), 01 (1deg), 5d (5deg).
%
%  INPUT VARIABLES
%  - gridLims: four-element vector delimiting the selected area. GRIDLIMS is
%    a vector of the form [x1 x2 y1 y2], representing the left, right, bottom 
%    and top limits of the grid, respectively.
%  - filePath (varargin{1}): full path of the bathymetry grid file, 
%    including extension.
%
%  OUTPUT VARIABLES
%  - x: vector of longitudes for the selected area [deg]
%  - y: vector of latitudes for the selected area [deg]
%  - z: vector of depths [m]
%  - t: vector of period identifiers.
%    # 0: year
%    # 1-12: january to december (respectively)
%    # 13-16: winter to fall (respectively)
%  - Q: array of dimensions [x,y,z,t] containing the temperature/salinity
%    [celsius, ppt], source identifier (sid), or type identifier (tid) 
%    information for the selected area and time periods.
%
%  FUNCTION DEPENDENCIES
%  - getCtdGridOne_InputControl
%  - below360
%  - woaPeriod
%
%  LIBRARY DEPENDENCIES
%  - Grid_Manipulation
%
%  FUNCTION CALLS
%  1. [x,y,z,Q] = getCtdGridOne(gridLims)
%  2. [x,y,z,Q] = getCtdGridOne(gridLims,filePath)
%
%  REFERENCES
%  - https://www.ncei.noaa.gov/products/world-ocean-atlas 
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  09 Apr 2023

function [x,y,z,t,Q] = getCtdGridOne(gridLims,varargin)

    % Variable input argument
    narginchk(1,2)

    % Input and error control
    filePath = getCtdGridOne_InputControl(gridLims,varargin);
    
    % Grid Resolution
    [xres,yres] = woaResolution(filePath);

    % Normalise Grid Limits (+/- degrees)
    gridLims(1) = below360(gridLims(1),'deg');
    gridLims(2) = below360(gridLims(2),'deg');
    
    % Adjust Grid Limits
    gridLims(3) = max(gridLims(3) - yres/2,-90);
    gridLims(4) = min(gridLims(4) + yres/2,90);
    if gridLims(1) == gridLims(2) % whole horizontal grid
        gridLims(2) = below360(gridLims(1) - xres,'deg');
    else % similar to FLOOR(x1) and CEIL(x2)
        gridLims(1) = below360(gridLims(1) - xres/2,'deg');
        gridLims(2) = below360(gridLims(2) + xres/2,'deg');
    end
    
    % Extract Bathymetry Grid
    [x,y,z,t,Q] = getCtdGridOne2d(gridLims,filePath);
end

function filePath = getCtdGridOne_InputControl(gridLims,varargin)
    
    % Variable Input Arguments
    varargin = varargin{1};
    nargin = 1 + numel(varargin);
    switch nargin
        case 1
            % Get file absolute path
            [fileName,fileDir] = uigetfile({'*.nc', 'NetCDF Files (*.nc)'},...
                'Pick WOA temperature/salinity grid file','MultiSelect','off');  
            filePath = fullfile(fileDir,fileName);
        case 2
            filePath = varargin{1};
    end  

    % Error Control
    if ~isnumeric(gridLims) || ~isvector(gridLims) || numel(gridLims) ~= 4
        error('GRIDLIMS must be a four-element numeric vector')
    end
    if ~isfile(filePath)
        error('FILEPATH is not a valid file path')
    end
    if gridLims(3) > gridLims(4)
       error('Wrong GRIDLIMS: bottom latitude is larger than top latitude')
    end
    if any(gridLims([1 2]) < -180) || any(gridLims([1 2]) > 180)
        error('Wrong GRIDLIMS: the longitude limits must be between -180 and 180')
    end
    if gridLims(3) < -90 || gridLims(4) > 90
        error('Wrong GRIDLIMS: the latitude limits must be between -90 and 90')
    end
end

function [x,y,z,t,Q] = getCtdGridOne2d(gridLims,filePath)

    % Load NetCDF File
    finfo = ncinfo(filePath);
    ncid = netcdf.open(filePath); % open selected netcdf file
    
    % Area limits
    x1 = gridLims(1); % left boundary
    x2 = gridLims(2); % right boundary
    y1 = gridLims(3); % bottom boundary 
    y2 = gridLims(4); % top boundary

    % Request variable identifiers (lon, lat, depth, period)
    xid = netcdf.inqVarID(ncid,'lon'); % longitude [deg]
    yid = netcdf.inqVarID(ncid,'lat'); % latitude [deg]
    zid = netcdf.inqVarID(ncid,'depth'); % depth [m]
    tid = netcdf.inqVarID(ncid,'time'); % time [months re 01-01-1955]

    % Request variable identifiers (salinity or temperature)
    if any(strcmp({finfo.Variables.Name}','s_an'))
        varName = 's_an'; % priority
    elseif any(strcmp({finfo.Variables.Name}','s_mn'))
        varName = 's_mn';
    elseif any(strcmp({finfo.Variables.Name}','t_an'))
        varName = 't_an'; % priority
    elseif any(strcmp({finfo.Variables.Name}','t_mn'))
        varName = 't_mn';
    end
    qid = netcdf.inqVarID(ncid,varName);

    % Variables
    x = below360(netcdf.getVar(ncid,xid)','deg'); % extract data from variable 'lon' (row vector)
    y = netcdf.getVar(ncid,yid)'; % extract data from variable 'lat' (row vector)
    z = netcdf.getVar(ncid,zid)'; % extract data from variable 'depth' (row vector)
    t_temp = netcdf.getVar(ncid,tid)'; % extract data from variable 'time' (row vector)
    
    % Extract Indices of Limiting Grid Elements
    ix1 = interp1(x,1:length(x),x1,'nearest','extrap');
    ix2 = interp1(x,1:length(x),x2,'nearest','extrap');
    iy1 = interp1(y,1:length(y),y1,'nearest','extrap');
    iy2 = interp1(y,1:length(y),y2,'nearest','extrap');

    % Extract selected bathymetry area
    ystart = iy1 - 1; % start index for latitude dimension
    ycount = iy2 - iy1 +  1; % number of selected latitudes
    zstart = 0;
    zcount = length(z);
    tstart = 0;
    tcount = length(t_temp);

    if ix1 > ix2 % if selected area includes end of grid (meridian/antimeridian)
        nLon = length(x);
        xstart_block1 = ix1 - 1; % start index for longitude dimension (1st block, referred to 0)
        xcount_block1 = abs(nLon - ix1 + 1); % number of selected longitudes (1st block)
        xstart_block2 = 0; % start index for longitude dimension (2nd block, referred to 0)
        xcount_block2 = ix2; % number of selected longitudes (2nd block)
        x = below360([netcdf.getVar(ncid,xid,xstart_block1,xcount_block1);...
            netcdf.getVar(ncid,xid,xstart_block2,xcount_block2)],'deg'); % extract longitude vector from selected area
        y = flipud(netcdf.getVar(ncid,yid,ystart,ycount)); % extract latitude vector from selected area (descending)
        Q = flipud(permute(...
            [netcdf.getVar(ncid,qid,[xstart_block1 ystart zstart tstart],...
            [xcount_block1 ycount zcount tcount]);...
            netcdf.getVar(ncid,qid,[xstart_block2 ystart zstart tstart],...
            [xcount_block2 ycount zcount tcount])],[2 1 3 4]));
    else
        xstart = ix1 - 1; % start index for longitude dimension (referred to 0)
        xcount = abs(ix2 - ix1 + 1); % number of selected longitudes
        x = below360(netcdf.getVar(ncid,xid,xstart,xcount),'deg'); % longitude vector from selected area (ascending)  
        y = flipud(netcdf.getVar(ncid,yid,ystart,ycount)); % latitude vector from selected area (descending)  
        Q = flipud(permute(netcdf.getVar(ncid,qid,[xstart ystart zstart tstart],...
            [xcount ycount zcount tcount]),[2 1 3 4]));
    end

    % Time Identifier
    [~,t] = woaPeriod(filePath);

    % Close NetCDF File
    netcdf.close(ncid) % close netcdf file
end
