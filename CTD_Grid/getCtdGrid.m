%  [x,y,z,t,Q] = getCtdGrid(gridLims,measure,period,fileDir)
%
%  DESCRIPTION
%  Returns the salinity/temperature grid Q and the vector of longitudes X,
%  latitudes Y, depths Z, and period identifier T for the selected horizontal 
%  limits GRIDLIMS and time frame PERIOD. The data is extracted from one or 
%  more World Ocean Atlas (WOA) netcdf (*.nc) grids of temperature/salinity, 
%  located in directory FILEDIR.
%
%  If no files matching the exact time frame are found in FILEDIR (e.g. 
%  PERIOD = 'year'), the function will look for files of shorter time frames
%  from which the average can be computed (e.g., PERIOD = 'winter' to 'fall', 
%  or PERIOD = 'january' to 'december').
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
%  - measure: character string representing the measure to look for.
%    # 'temperature': looks for NetCDF files containing temperature data.
%    # 'salinity': looks for NetCDF files containing salinity data.
%  - period: character string specifying the time frame for the output 
%    temperature/salinity grid. There are 17 options available:
%
%     ANNUAL         SEASONAL       MONTHLY
%     'year'         'winter'       'january'
%                    'spring'       'february'
%                    'summer'       'march'
%                    'fall'         'april'
%                                   'may'
%                                   'june'
%                                   'july'
%                                   'august'
%                                   'september' 
%
%  - fileDir: folder where the WOA NetCDF files (.nc) are stored.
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
%  - getCtdGrid_InputControl
%  - initialiseWoaInfo
%  - isCtdFile
%  - woaInfo
%  - getCtdGrid2009
%  - getCtdGrid2018
%  - identifyPeriod
%  - getCtdGridOne
%
%  FUNCTION CALLS
%  1. [x,y,z,t,Q] = getCtdGrid(gridLims,measure,period,fileDir)
%
%  REFERENCES
%  - https://www.ncei.noaa.gov/products/world-ocean-atlas
%
%  See also getCtdGridOne
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function [x,y,z,t,Q] = getCtdGrid(gridLims,measure,period,fileDir)
   
    % Input and Error Control
    getCtdGrid_InputControl(gridLims,measure,period,fileDir);

    % Identify Valid Files and Related Information
    dirInfo = dir(strcat(fileDir,'\*.nc')); 
    fileNames = {dirInfo.name}';
    filePaths = fullfile(fileDir,fileNames);
    nFiles = numel(fileNames);
    Info = initialiseWoaInfo();
    for m = 1:nFiles
%         if isCtdFile(filePaths{m}) % PROVISIONALLY REMOVED - CHECK !!!!
            Info(m) = woaInfo(filePaths{m});
%         end
    end

    % WOA Version and Grid Resolution
    woaVer = unique([Info.version]);
    gridRes = unique([Info.lonResolution]); % lonResolution = latResolution
    isResUnique = isscalar(gridRes);
    isVerUnique = isscalar(woaVer);

    % Error control
    if ~isVerUnique
        error(['The NetCDF files in FILEDIR for MEASURE = ''%s'' belong to '...
            'more than one version of the World Ocean Atlas.'],measure)
    end
    if ~isResUnique
        error(['The NetCDF files in FILEDIR for MEASURE = ''%s'' have '...
            'different grid resolutions.'],measure)
    end
    if isscalar(Info) && isempty(Info(1).version)
        error(['No valid NetCDF files could be found in FILEDIR for '...
            'MEASURE = ''%s''.'],measure)
    end

    % Select Target Files
    if ~isempty(Info(1).version)
        isMeasure = strcmp({Info.measure},measure);
        filePaths = filePaths(isMeasure);
        Info = Info(isMeasure);
    end
    
    % Get CTD based on WOA Version
    if woaVer == 2009
        [x,y,z,t,Q] = getCtdGrid2009(gridLims,measure,period,Info,filePaths);
    else % woaVer == [2013, 2018, 2023]
        [x,y,z,t,Q] = getCtdGrid2018(gridLims,measure,period,Info,filePaths);
    end   
end

function getCtdGrid_InputControl(gridLims,measure,period,fileDir)

    % Error Control
    if ~isnumeric(gridLims) || ~isvector(gridLims) || numel(gridLims) ~= 4
        error('GRIDLIMS must be a four-element numeric vector')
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
    if ~ischar(measure) || ~any(strcmp(measure,{'temperature','salinity'}))
        error(['MEASURE is not a valid character string (''temperature'', '...
            '''salinity'').'])
    end
    validPeriods = {'year','january','february','march','april','may',...
        'june','july','august','september','october','november',...
        'december','winter','spring','summer','fall'};
    if ~ischar(period) || ~any(strcmp(period,validPeriods))
        error('PERIOD is not a valid string')
    end
    if ~isfolder(fileDir)
        error('FILEDIR is not a valid directory')
    end
end

function [x,y,z,t,Q] = getCtdGrid2009(gridLims,measure,period,Info,filePaths)
    % Convert period to month or season index
    [periodGroup_target,periodId_target] = identifyPeriod(period);
    
    % Extract Files Information
    periodGroup_files = {Info.periodGroup};

    % Extract CTD Grid
    switch periodGroup_target
        case 'annual'
            isAnnual = strcmp(periodGroup_files,'annual');
            isSeasonal = strcmp(periodGroup_files,'seasonal');
            isMonthly = strcmp(periodGroup_files,'monthly');

            if any(isAnnual) % OK!
                filePath = filePaths{isAnnual};
                [x,y,z,t,Q] = getCtdGridOne(gridLims,filePath);
            else            
                if any(isSeasonal) % OK!
                    iFile = find(isSeasonal);
                elseif any(isMonthly) % OK!
                    iFile = find(isMonthly);
                else
                    error(['Missing NetCTD files needed for the '...
                        'computation of the %s %s profiles'],...
                        periodGroup_target,measure)
                end
                filePath = filePaths{iFile};
                [x,y,z,t,Q] = getCtdGridOne(gridLims,filePath);
                Q = mean(Q,4);        
            end

        case 'seasonal'
            isSeasonal = strcmp(periodGroup_files,'seasonal');
            isMonthly = strcmp(periodGroup_files,'monthly');

            if any(isSeasonal)
                filePath = filePaths{isSeasonal};
                [x,y,z,~,Q] = getCtdGridOne(gridLims,filePath);
                t = periodId_target;
                Q = Q(:,:,:,t - 12);
            else
                if any(isMonthly)
                    iFile = find(isMonthly);
                    monthIdsInSeason = [1 2 3] + 3*(periodId_target - 13);    
                    filePath = filePaths{iFile}; %#ok<*FNDSB>
                    [x,y,z,~,Q] = getCtdGridOne(gridLims,filePath);
                    t = monthIdsInSeason;
                    Q = mean(Q(:,:,:,monthIdsInSeason),4);
                else
                    error(['Missing NetCTD files needed for the '...
                        'computation of the %s %s profiles'],...
                        periodGroup_target,measure)
                end
            end 

        case 'monthly'
            isMonthly = strcmp(periodGroup_files,'monthly');
            
            if any(isMonthly)
                filePath = filePaths{isMonthly};
                [x,y,z,~,Q] = getCtdGridOne(gridLims,filePath);
                t = periodId_target;
                Q = Q(:,:,:,t);
            else
                error(['Missing NetCTD files needed for the '...
                    'computation of the %s %s profiles'],...
                    periodGroup_target,measure)
            end
    end
end

function [x,y,z,t,Q] = getCtdGrid2018(gridLims,measure,period,Info,filePaths)
    % Convert period to month or season index
    [periodGroup_target,periodId_target] = identifyPeriod(period);
    
    % Extract Files Information
    periodGroup_files = {Info.periodGroup};
    periodIds_files = {Info.periodIds};

    % Extract CTD Grid
    switch periodGroup_target
        case 'annual'
            isAnnual = strcmp(periodGroup_files,'annual');
            isSeasonal = strcmp(periodGroup_files,'seasonal');
            isMonthly = strcmp(periodGroup_files,'monthly');

            if any(isAnnual) % OK!
                filePath = filePaths{isAnnual};
                [x,y,z,t,Q] = getCtdGridOne(gridLims,filePath);
            else            
                if any(isSeasonal) % OK!
                    iFiles = find(isSeasonal);
                    periodIds_group = 13:16;   
                elseif any(isMonthly) % OK!
                    iFiles = find(isMonthly);
                    periodIds_group = 1:12;
                else
                    error(['Missing NetCTD files needed for the '...
                        'computation of the %s %s profiles'],...
                        periodGroup_target,measure)
                end

                periodIds = [periodIds_files{iFiles}];
                if all(ismember(periodIds_group,periodIds))
                    nFiles = length(iFiles);
                    for m = 1:nFiles
                        filePath = filePaths{iFiles(m)};
                        [x,y,z,t(m),Q(:,:,:,m)] = getCtdGridOne(gridLims,filePath);
                    end
                    Q = mean(Q,4);
                else
                    error(['Missing NetCTD files needed for the '...
                        'computation of the %s %s profiles'],...
                        periodGroup_target,measure)
                end         
            end

        case 'seasonal'
            isSeasonal = strcmp(periodGroup_files,'seasonal');
            isMonthly = strcmp(periodGroup_files,'monthly');

            if any(isSeasonal)
                periodIds = [periodIds_files{isSeasonal}];
                iSeasonal = find(isSeasonal);
                iFile = iSeasonal(periodIds == periodId_target);               
                if ~isempty(iFile)
                    filePath = filePaths{iFile};
                    [x,y,z,t,Q] = getCtdGridOne(gridLims,filePath);
                else
                    error(['Missing NetCTD files needed for the '...
                        'computation of the %s %s profiles'],...
                        periodGroup_target,measure)
                end 
            else
                if any(isMonthly)
                    monthIdsInSeason = [1 2 3] + 3*(periodId_target - 13);                    
                    periodIds = [periodIds_files{isMonthly}];
                    iMonthly = find(isMonthly);
                    iFiles = iMonthly(ismember(periodIds,monthIdsInSeason));
                    nFiles = length(iFiles);
                    if nFiles == 3
                        for m = 1:nFiles
                            filePath = filePaths{iFiles(m)}; %#ok<*FNDSB>
                            [x,y,z,t(m),Q(:,:,:,m)] = getCtdGridOne(gridLims,filePath);
                        end
                        Q = mean(Q,4);
                    else
                        error(['Missing NetCTD files needed for the '...
                        'computation of the %s %s profiles'],...
                        periodGroup_target,measure)
                    end 
                else
                    error(['Missing NetCTD files needed for the '...
                        'computation of the %s %s profiles'],...
                        periodGroup_target,measure)
                end
            end 

        case 'monthly'
            isMonthly = strcmp(periodGroup_files,'monthly');

            if any(isMonthly)
                periodIds = [periodIds_files{isMonthly}];
                iMonthly = find(isMonthly);
                iFile = iMonthly(periodIds == periodId_target);               
                if ~isempty(iFile)
                    filePath = filePaths{iFile};
                    [x,y,z,t,Q] = getCtdGridOne(gridLims,filePath);
                else
                    error(['Missing NetCTD files needed for the '...
                        'computation of the %s %s profiles'],...
                        periodGroup_target,measure)
                end 
            else
                error(['Missing NetCTD files needed for the '...
                    'computation of the %s %s profiles'],...
                    periodGroup_target,measure)
            end
    end
end
