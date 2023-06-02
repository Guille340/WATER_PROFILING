%  [lonRes,latRes] = woaResolution(filePath)
%
%  DESCRIPTION
%  Returns the horizontal and vertical resolution step [LONRES, LATRES]
%  of the World Ocean Atlas (WOA) NetCDF file in FILEPATH. The WOA grids
%  from version 2009 supports 1 and 5 degrees resolution. Later WOA grid
%  versions also support 0.25 degrees resolution.
%
%  INPUT VARIABLES
%  - filePath: absolute path of a WOA NetCDF file.
%
%  OUTPUT VARIABLES
%  - lonRes: horizontal resolution step of the grid [deg]
%  - latRes: vertical resolution step of the grid [deg]
%
%  INTERNALLY CALLED FUNCTIONS
%  - None
%
%  FUNCTION CALLS
%  1. [lonRes,latRes] = woaResolution(filePath)
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function [lonRes,latRes] = woaResolution(filePath)

% Error Control
if ~isfile(filePath)
    error('FILEPATH is not a valid file path')
end

% Load NetCDF File
finfo = ncinfo(filePath);

% Extract Latitude/Longitude Resolutions
attributeNames = {finfo.Attributes.Name}';
attributeValues = {finfo.Attributes.Value}';
isLonRes = strcmp(attributeNames,'geospatial_lon_resolution');
isLatRes = strcmp(attributeNames,'geospatial_lat_resolution');
lonRes = lower(attributeValues{isLonRes});
latRes = lower(attributeValues{isLatRes});

% Extract Numeric Resolution
if ischar(lonRes)
    lonRes = str2double(lonRes(1:4));
    latRes = str2double(latRes(1:4));
end
