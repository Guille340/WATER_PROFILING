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
%    # longitude: vector of longitudes for the points in the transect [deg]
%    # latitude: vector of latitudes for the points in the transect [deg]
%    # range: vector of distances between each point in the transect and
%      the start of the transect [m]
%    # bearing: geographic angle of the transect (0 = North, 90 = East).
%    # depth: vector of depths (common to all transect points) [m]
%    # data: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] containing
%      the temperature/salinity data for each depth and point in a transect.
%    # measure: type of data ('temperature' or 'salinity')
%    # period: period identifier (0 = year, 1-12 = jan to dec, 13-16 = winter
%      to fall). It may contain more than one value (e.g. for winter period
%      we can have PERIOD = 13 or PERIOD = [1, 2, 3] if obtained from 
%      individual monthly files).
%    # startPoint: two-element vector containing the latitude and longitude
%      of the start point of the transect [deg]
%    # endPoint: two-element vector containing the latitude and longitude
%      of the end point of the transect [deg]
%    # maxRange: length of the transect [m]
%    # rangeStep: distance between consecutive points in a transect [m]
%    # interpMethod: grid interpolation method ('nearest' or 'linear').
%     
%  FUNCTION DEPENDENCIES
%  - None
%
%  LIBRARY DEPENDENCIES
%  - None
%  
%  FUNCTION CALLS
%  1. CtdProfile = initialiseCtdProfile()
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function CtdProfile = initialiseCtdProfile()

CtdProfile = struct('longitude',[],'latitude',[],'range',[],...
    'bearing',[],'depth',[],'data',[],'measure',[],'period',[],...
    'startPoint',[],'endPoint',[],'maxRange',[],'rangeStep',[],...
    'interpMethod',[]);
