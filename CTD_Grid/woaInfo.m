%  Info = woaInfo(filePath)
%
%  DESCRIPTION
%  Given the FILEPATH location of a World Ocean Atlas (WOA) NetCDF file, the 
%  function returns a one-element structure INFO containing fields with 
%  relevant information for the extraction of gridded CTD data.
%
%  INPUT VARIABLES
%  - filePath: absolute path of a WOA NetCDF file.
%
%  OUTPUT VARIABLES
%  - Info: single-element structure with the following empty fields
%    # version: version of the WOA file (2009, 2013, 2018).
%    # measure: physical measure in the WOA file ('temperature', 'salinity').
%    # lonResolution: horizontal grid resolution, in degrees (0.25, 1, 5)
%    # lonResolution: vertical grid resolution, in degrees (0.25, 1, 5)
%    # periodGroup: period category ('annual', 'seasonal', 'monthly')
%    # periodIds: period identifier(s) (0 for 'year', 1-12 for 'january' to
%      'december', or 13-16 for 'winter' to 'fall')
%    # periodNames: name of period ('year', 'january' to 'february', or 
%      'winter' to 'fall').
%
%  INTERNALLY CALLED FUNCTIONS
%  - woaVersion
%  - woaMeasure
%  - woaResolution
%  - woaPeriod
%
%  FUNCTION CALLS
%  1. Info = woaInfo(filePath)
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function Info = woaInfo(filePath)

% Error Control
if ~isfile(filePath)
    error('FILEPATH is not a valid file path')
end

% Extract Parameters
woaVer = woaVersion(filePath);
measure = woaMeasure(filePath);
[lonRes,latRes] = woaResolution(filePath);
[periodGroup,periodIds,periodNames] = woaPeriod(filePath);

% Output Structure
Info.version = woaVer;
Info.measure = measure;
Info.lonResolution = lonRes;
Info.latResolution = latRes;
Info.periodGroup = periodGroup;
Info.periodIds =  periodIds;
Info.periodNames = periodNames;