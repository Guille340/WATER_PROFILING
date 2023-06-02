%  CtdProfiles = getCtdProfiles(fileDir, startPoints, endPoints,...
%      rangeStep, measure, period, varargin)
%
%  DESCRIPTION
%  Returns a multi-element structure CTDPROFILES containing the geographic
%  positions, relative distances and angles, and configuration information
%  for each selected radial transect and its query points. The temperature 
%  or salinity grid and its longitude, latitude and depth vectors [x, y, z]
%  are extracted from NetCDF (.nc) World Ocean Database file(s) located in
%  directory FILEDIR.
%
%  The query points within each transect are determined by the geographic
%  start and end positions (STARTPOINTS, ENDPOINTS) and the RANGESTEP or
%  distance between points. The type of data stored in the grid (temperature, 
%  salinity) is given by MEASURE. The data is extracted for the specified
%  PERIOD of the year.
%
%  INPUT VARIABLES
%  - filePath: full path of the salinity or temperature grid file, including
%    extension. This must be a suppported NetCDF (.nc) WOA CTD grid. See 
%    function GETCTDGRIDONE for supported WOA CTD versions.
%  - startPoints: array of dimensions [M,2] where each row is the latitude 
%    and longitude in degrees of the start points of each radial transect.
%  - endPoints: array of dimensions [M,2] where each row is the latitude 
%    and longitude in degrees of the end points of each radial transect.
%  - rangeStep: distance between points within each radial transect [m].
%  - measure: string indicating the type of data in the grid Q. Two options:
%    'temperature' and 'salinity'.
%  - period: string specifying the time of the year that the data belongs
%    to. You can choose a month ('january' to 'december'), season ('winter'
%    to 'fall') or full year ('year').
%
%  OUTPUT VARIABLES
%  - CtdProfiles: multi-element structure containing the geographic positions,
%    relative distances and angles, and configuration information for each
%    radial transect. Each element corresponds to one transect. For details 
%    about its fields, see initialiseCtdProfile.
%
%  FUNCTION DEPENDENCIES
%  - getCtdProfiles_InputControl
%  - boundaries
%  - getCtdGrid
%  - monotonicx
%  - shift2angle
%  - vincenty
%  - filterGrid
%  - initialiseCtdProfile
%  - vincentyDirect
%
%  LIBRARY DEPENDENCIES
%  - CTD_Profiles
%  - Grid_Manipulation
%  - Grid_Filtering
%  - Distance_Bearing
%  
%  FUNCTION CALLS
%  1. CtdProfiles = getCtdProfiles(fileDir, startPoints, endPoints,...
%      rangeStep, measure, period)
%
%  2. CtdProfiles = getCtdProfiles(..., PROPERTY, VALUE)
%
%     PROPERTIES            DEFAULT VALUE
%     ===================================
%     'InterpMethod'        'nearest'
%     'CutoffType'          1
%     'WindowType'          'rectwin'
%     'Precision'           12
%
%  See also initialiseCtdProfile
   
%  VERSION 2.0
%  Author: Guillermo Jimenez Arranz
%  Date: 17 Apr 2023
%  Updates
%  - Added call to getCtdGrid to obtain a CTD grid that encloses the transects, 
%    instead to accepting the grid [x,y,Q] as input. 
%  - Added function isWithinBounds to simplify the code that verifies
%    whether the transects are within the limits of the grid. However, since 
%    getCtdGrid is called internally, this verification step is redundant
%    and can be removed.
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function CtdProfiles = getCtdProfiles(fileDir, startPoints, endPoints,...
    rangeStep, measure, period, varargin)

    % Check Number of Input Arguments
    narginchk(6,14)
    nVarargin = nargin - 6;
    if rem(nVarargin,2)
        error('Property and value input arguments must come in pairs')
    end

    % Input and Error Control
    [interpMethod, cutoffType, windowType, prec] = ...
        getCtdProfiles_InputControl(fileDir,startPoints,endPoints,...
        rangeStep,measure,period,varargin);
    
    % Extract Boundary Limits for the Set of Bathymetry Transects
    [minLon,maxLon,minLat,maxLat] = boundaries(...
        [startPoints(:,2); endPoints(:,2)],[startPoints(:,1); endPoints(:,1)]);

    % Extract CTD Data
    [x,y,z,~,Q] = getCtdGrid([minLon maxLon minLat maxLat],measure,...
        period,fileDir);

    % Convert Depth to Float if Integer
    if isa(Q,'integer'), Q = single(Q); end

    % Definitions
    soulat = startPoints(:,1); % source latitudes vector [nTransects,1] [deg]
    soulon = startPoints(:,2); % source longitudes vector [nTransects,1] [deg]
    reclat = endPoints(:,1); % receiver latitudes vector [nTransects,1] [deg]
    reclon = endPoints(:,2); % receiver longitudes vector [nTransects,1] [deg]

    % Error management (do transects exceed the grid limits?)
    [minLon,maxLon,minLat,maxLat] = boundaries(x,y);
    if ~isWithinBounds([soulon;reclon],[soulat;reclat],...
            [minLon,maxLon,minLat,maxLat])
        error('\nSome of the profiles exceed the limits of the CTD grid.')
    end
    
    % Normalise angles in 'grid' (X,Y)
    x = monotonicx(x);

    % Generate Grid Mesh
    [X,Y] = meshgrid(x,y);

    % Define maxRanges and bearing1
    nTransects = length(soulat); % number of transects
    [maxRanges,bearing1,~] = vincenty(soulat,soulon,reclat,reclon); % startPoints-endPoints distance and bearing [nTransects,1]
    
    % Generate filtered grid
    nDepths = length(z);
    if strcmp(interpMethod,'linear')
        for m = 1:nDepths
            [X,Y,Q(:,:,m)] = filterGrid(X,Y,Q(:,:,m),rangeStep,...
                'CutoffType',cutoffType,'WindowType',windowType,...
                'Precision',prec);
        end  
    end

    % Initialise Profiles Structure
    CtdProfiles(1) = initialiseCtdProfile();

    % Generate bathymetry transects (lines of query points);
    for k = 1:nTransects
        rangesInTransect = (0:rangeStep:maxRanges(k))'; 
        [yp0,xp0,~] = vincentyDirect(soulat(k),soulon(k),bearing1(k),...
            rangesInTransect,'warning',false);

        % Calculate Temperature/Salinity Profiles per Point
        nPoints = length(xp0);
        ctdData = zeros(nPoints,nDepths);
        for q = 1:nDepths
            ctdData(:,q) = interp2(X,Y,Q(:,:,q),xp0,yp0,interpMethod);
        end
        ctdData(ctdData > 1e2) = NaN; % remove values below seabed

        % Populate Profiles Structure
        CtdProfiles(k).longitude = xp0; % geodetic horizontal positions in transect k
        CtdProfiles(k).latitude = yp0; % geodetic vertical positions in transect k
        CtdProfiles(k).range = rangesInTransect; % distances in transect k [P(k),1]
        CtdProfiles(k).bearing = below360(round(bearing1(k),3),'deg+');
        CtdProfiles(k).depth = z;
        CtdProfiles(k).data = ctdData;
        CtdProfiles(k).measure = measure;
        CtdProfiles(k).period = period;
        CtdProfiles(k).startPoint = single([yp0(1), xp0(1)]);
        CtdProfiles(k).endPoint = single([yp0(end), xp0(end)]);
        CtdProfiles(k).maxRange = maxRanges(k);
        CtdProfiles(k).rangeStep = rangeStep;
        CtdProfiles(k).interpMethod = interpMethod;
    end
end

function [interpMethod, cutoffType, windowType, prec] = ...
    getCtdProfiles_InputControl(fileDir,startPoints,endPoints,...
    rangeStep,measure,period,varargin)

    % Initialise Default Parameters
    interpMethod = 'nearest';
    cutoffType = [];
    windowType = '';
    prec = 12;

    % Retrieve Input Variables
    varargin = varargin{1};
    nVarargin = length(varargin);
    for m = 1:2:nVarargin
        inputProperty = lower(varargin{m}); % case insensitive
        inputProperties = lower({'InterpMethod','CutoffType',...
            'WindowType','Precision'});
        if ~ismember(inputProperty,inputProperties)
            error('Invalid input property')
        else
            switch inputProperty
                case 'interpmethod'
                    interpMethod = varargin{m+1};
                case 'cutofftype'
                    cutoffType = varargin{m+1};
                case 'windowtype'
                    windowType = varargin{m+1};
                case 'precision'
                    prec = varargin{m+1};
            end
        end
    end
    
    % Error control (variable input arguments)
    if ~ischar(interpMethod) || ~ismember(interpMethod,{'nearest','linear'})
        interpMethod = 'nearest';
        warning(['INTERPMETHOD must be a valid character string '...
            '(''linear'' or ''nearest''). INTERPMETHOD = %s will be used'],...
            interpMethod)
    end
    if strcmp(interpMethod,'linear')
        if ~isnumeric(cutoffType) || isscalar(cutoffType) ...
                || ~any(cutoffType == [0,1,2])
            cutoffType = 1;
            warning(['CUTOFFTYPE must be a number equal to 0, 1 or 2. ' ...
                'CUTOFFTYPE = 1 will be used'],cutoffType)
        end
        if ~ischar(windowType) || ~any(strcmpi(windowType,{'rectwin','hanning'}))
            windowType = 'rectwin';
            warning(['WINDOWTYPE is not a valid string. WINDOWTYPE = ''%s'' '...
                'will be used'],windowType)
        end
    end
    if ~isscalar(prec) || ~isnumeric(prec) || prec <= 0
        prec = 12;
        warning(['PRECISION must be a positive scalar. PRECISION = %d '...
                'will be used'],prec)
    else
        if ~rem(prec,1) 
            prec = ceil(prec);
        end
    end

    % Error control (general)
    if ~ischar(fileDir) || ~isfolder(fileDir)
        error('FILEDIR is not a valid directory') 
    end
    if ~isnumeric(startPoints) || ~isnumeric(endPoints) ...
            || ~isequal(size(startPoints),size(endPoints)) ...
            || size(startPoints,2)~= 2
        error(['STARTPOINTS and ENDPOINTS must be two-column numeric arrays of '...
            'the same size'])
    end
    if ~isscalar(rangeStep) || ~isnumeric(rangeStep) || rangeStep <= 0
        error('RANGESTEP must be a positive scalar')
    end
    if ~any(strcmp(measure,{'temperature','salinity'}))
        error('MEASURE is not a valid string (''temperature'' or ''salinity''')
    end
    validPeriods = {'year','january','february','march','april','may',...
        'june','july','august','september','october','november','december',...
        'winter','spring','summer','fall'};
    if ~any(strcmp(period,validPeriods))
        error('PERIOD is not a valid string.')
    end
end
