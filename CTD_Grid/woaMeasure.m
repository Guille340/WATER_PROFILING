%  measure = woaMeasure(filePath)
%
%  DESCRIPTION
%  Given the FILEPATH location of a World Ocean Atlas (WOA) NetCDF file, the 
%  function returns the MEASURE of the CTD gridded data ('temperature' or
%  'salinity'). The function returns an empty string ('') if the measure in
%  the grid is neither temperature nor salinity.
%
%  INPUT VARIABLES
%  - filePath: absolute path of a WOA NetCDF file.
%
%  OUTPUT VARIABLES
%  - measure: physical measure of the CTD gridded data ('temperature' or
%    'salinity'). 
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

function measure = woaMeasure(filePath)

% Error Control
if ~isfile(filePath)
    error('FILEPATH is not a valid file path')
end

% Load NetCDF File
finfo = ncinfo(filePath);
attributeNames = {finfo.Attributes.Name}';
attributeValues = {finfo.Attributes.Value}';
isTitle = strcmp(attributeNames,'title');
fileTitle = lower(attributeValues{isTitle});

% Identify Measure
if contains(fileTitle,'temperature')
    measure = 'temperature';
elseif contains(fileTitle,'salinity')
    measure = 'salinity';
else
    measure = '';
end