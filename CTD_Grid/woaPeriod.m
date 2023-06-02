%  [periodGroup,periodIds,periodNames] = woaPeriod(filePath)
%
%  DESCRIPTION
%  Given the FILEPATH location of a World Ocean Atlas (WOA) NetCDF file, the 
%  function returns the names (PERIODNAMES), numeric identifiers (PERIODIDS)
%  and category (PERIODGROUP) of the time periods for which grid data is
%  available.
%
%  The function supports WOA versions 2009, 2013, and 2018.
%
%  INPUT VARIABLES
%  - filePath: absolute path of a WOA NetCDF file.
%
%  OUTPUT VARIABLES
%  - periodGroup: category of the periods in the NetCDF file.
%    # 'annual': for PERIOD = 'year'
%    # 'seasonal': for PERIOD = 'winter' to 'fall'
%    # 'monthly': for PERIOD = 'january' to 'december'
%  - periodIds: numbers representing the periods in the NetCDF file.
%    # 0: for PERIOD = 'year'
%    # 1-12: for PERIOD = 'january' to 'december'
%    # 13-16: for PERIOD = 'winter' to 'fall'
%  - periodNames: names of the periods in the NetCDF file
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
%  INTERNALLY CALLED FUNCTIONS
%  - None
%
%  FUNCTION CALLS
%  1. [periodGroup,periodIds,periodNames] = woaPeriod(filePath)
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function [periodGroup,periodIds,periodNames] = woaPeriod(filePath)

% Error Control
if ~isfile(filePath)
    error('FILEPATH is not a valid file path')
end

% Load NetCDF File
finfo = ncinfo(filePath); % information fro

% WOA Version
woa_ver = woaVersion(filePath);

% Extract Title Attribute
iTitle = strcmpi({finfo.Attributes.Name},'title');
fileTitle = lower(finfo.Attributes(iTitle).Value);

% Time Identifier
if woa_ver == 2009
    periods = {'annual','monthly','seasonal'};
    nPeriods = length(periods);
    iPeriods = false(nPeriods,1);
    for m = 1:nPeriods
        if ~isempty(strfind(fileTitle,periods{m}))
            iPeriods(m) = true;
        end
    end
    
    switch periods{iPeriods}
        case 'annual'
            periodGroup = 'annual';
            periodIds = 0;
            periodNames = {'year'};
        case 'monthly'
            periodGroup = 'monthly';
            periodIds = 1:12;
            periodNames = {'january','february','march','april','may','june',...
                'july','august','september','october','november','december'};
        case 'seasonal'
            periodGroup = 'seasonal';
            periodIds = 13:16;
            periodNames = {'winter','spring','summer','fall'};
    end
else % woa_ver = [2013, 2018]
    periods = {'annual','january','february','march','april','may','june',...
    'july','august','september','october','november','december',...
    'winter','spring','summer','fall'};
    nPeriods = length(periods);
    iPeriods = false(nPeriods,1);
    for m = 1:nPeriods
        if ~isempty(strfind(fileTitle,periods{m}))
            iPeriods(m) = true;
        end
    end
    periodIds = find(iPeriods) - 1;
    periodNames = periods(iPeriods);
    if periodIds == 0
        periodGroup = 'annual';
    elseif any(periodIds == 1:12)
        periodGroup = 'monthly';
    else % periodIds == 13:16
        periodGroup = 'seasonal';
    end
end
