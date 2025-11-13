%  CtdProfile = initialiseCtdProfile()
%
%  DESCRIPTION
%  Initialises a CTDPROFILE structure containing geographic positions, relative
%  distances and angles, CTD data, and configuration information for a radial 
%  transect and its query points. The structure is initialised with empty 
%  values.
%
%  INPUT VARIABLES
%  - None
%
%  OUTPUT VARIABLES
%  - CtdProfile: one-element CTD profile structure with the fields
%    # bearing: geographic angle of the transect (0 = North, 90 = East).
%    # range: vector of distances between each point in the transect and
%      the start of the transect [m]
%    # depth: vector of depths (common to all transect points) [m]
%    # data: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] containing
%      the temperature/salinity data for each depth and point in a transect.
%    # measure: type of data ('temperature' or 'salinity')
%    
%  FUNCTION DEPENDENCIES
%  - None
%
%  LIBRARY DEPENDENCIES
%  - None
%  
%  FUNCTION CALLS
%  1. CtdProfile = initialiseCtdProfile()
   
%  VERSION 2.0
%  Author: Guillermo Jimenez Arranz
%  Date: 11 Nov 2025
%  - Removed unnecessary fields in CtdProfile structure (removed latitude,
%    longitude, period, startPoint, endPoint, maxRange, rangeStep, and
%    interpMethod).
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function CtdProfile = initialiseCtdProfile()

CtdProfile = struct(...
    'latitude', [], ...
    'longitude', [], ...
    'bearing', [], ...
    'range', [], ...
    'depth', [], ...
    'temperature', [], ...
    'salinity', [], ...
    'period', []);
