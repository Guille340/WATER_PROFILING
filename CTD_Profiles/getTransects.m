%  [startPoints,endPoints] = getTransects(soulat,soulon,angles,maxRange)
%
%  DESCRIPTION
%  Generates two vectors STARTPOINTS and ENDPOINTS containing the start and 
%  end position of all transects. 
%
%  The end position of each transect is calculated using the source position 
%  (SOULAT,SOULON), the direction of the transect (ANGLES) and its length 
%  (MAXRANGE). Each transect line is defined by a pair of points 
%  [STARTPOINTS(m,:), ENDPOINTS(m,:)] and represents one sound propagation 
%  path to be modelled. 
%
%  INPUT VARIABLES
%  - soulat: latitude of start point [deg] 
%  - soulon: longitude of start point [deg] 
%  - angles: vector containing the geographic directions of the transects 
%    (0 = N, +90 = E) [deg] 
%  - maxRange: radius of transects [m]
%
%  OUTPUT VARIABLES
%  - startPoints: array of start positions for the transects, with one datum 
%    (lat,lon) per row ([L,2]) [deg] 
%  - endPoints: array of end positions for the transects, with one datum 
%    (lat,lon) per row ([L,2]) [deg] 
%
%  FUNCTION DEPENDENCIES
%  - below360
%  - vincentyDirect
%
%  LIBRARY DEPENDENCIES
%  - Distance_Bearing

%  VERSION 1.1
%  Author: Guillermo Jimenez Arranz
%  Date: 30 Mar 2023
%  Updates
%  - Updated the error control section for tighter checks on the input
%    arguments
%  - Updated help for clarity
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  3 Apr 2015

function [startPoints,endPoints] = getTransects(soulat,soulon,angles,maxRange)

% Error control
if ~isscalar(soulat) || ~isnumeric(soulat) || soulat > 90 || soulat < -90
    error('SOULAT must be a single number between -90 and 90')
end
if ~isscalar(soulon) || ~isnumeric(soulon) || soulon > 360 || soulon < -360
    error('SOULON must be a single number between -360 and 360')
end
if ~isvector(angles) || ~isnumeric(angles) || any(angles > 360) ...
        || any(angles < -360)
    error('ANGLES must be a vector of numeric values between -360 and 360')
end
if ~isscalar(maxRange) || ~isnumeric(maxRange) || maxRange <= 0
    error('MAXRANGE must be a positive number')
end

% Start and end positions for all transects
angles = angles(:); % convert to column vector
nProfiles = length(angles); % number of transects
soulat = repmat(soulat,nProfiles,1); % source latitude vector [deg]
soulon = repmat(soulon,nProfiles,1); % source longitude vector [deg]
[reclat,reclon,~] = vincentyDirect(soulat,soulon,angles,maxRange); % receiver latitude and longitude vectors [deg]

% Convert longitudes to degrees between -180 and 180
startPoints = [soulat below360(soulon,'deg')]; % matrix of geographic start positions for all transects
endPoints = [reclat below360(reclon,'deg')]; % matrix of geographic end positions for all transects
