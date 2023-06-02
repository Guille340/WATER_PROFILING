%  Info = initialiseWoaInfo()
%
%  DESCRIPTION
%  Initialises an INFO structure with relevant fields from a World Ocean
%  Atlas (WOA) NetCDF file. The Info structure is used by GETCTD to quickly
%  access key information from a WOA NetCDF file, such as WOA version,
%  measure (e.g., temperature), grid resolution (e.g., 1 degree), and time
%  period (e.g., winter).
%
%  INPUT VARIABLES
%  - None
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
%  - None
%
%  FUNCTION CALLS
%  1. [periodGroup,periodId] = identifyPeriod(period)
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function Info = initialiseWoaInfo()

Info = struct('version',[],'measure',[],'lonResolution',[],...
    'latResolution',[],'periodGroup',[],'periodIds',[],'periodNames',[]);

