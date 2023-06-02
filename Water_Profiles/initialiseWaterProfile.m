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
%  - WaterProfile: one-element water profile structure with the fields   
%    # longitude: vector of longitudes for the points in the transect [deg]
%    # latitude: vector of latitudes for the points in the transect [deg]
%    # range: vector of distances between each point in the transect and
%      the start of the transect [m]
%    # bearing: geographic angle of the transect (0 = North, 90 = East).
%    # depth: vector of depths (common to all transect points) [m]
%    # temperature: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] 
%      containing the temperature for each depth and point in a transect [°C]
%    # salinity: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] 
%      containing the salinity for each depth and point in a transect [ppt]
%    # soundSpeed: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] 
%      containing the temperature for each depth and point in a transect [m/s]
%    # density: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] 
%      containing the density for each depth and point in a transect [kg m-3]
%    # absorption: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] 
%      containing the volume attenuation for each depth and point in a 
%      transect [db/wavelength]
%    # Period: period identifier (0 = year, 1-12 = jan to dec, 13-16 = winter
%      to fall). It may contain more than one value (e.g. for winter period
%      we can have PERIOD = 13 or PERIOD = [1, 2, 3] if obtained from 
%      individual monthly files).
%    # StartPoint: two-element vector containing the latitude and longitude
%      of the start point of the transect [deg]
%    # EndPoint: two-element vector containing the latitude and longitude
%      of the end point of the transect [deg]
%    # MaxRange: length of the transect [m]
%    # RangeStep: distance between consecutive points in a transect [m]
%    # InterpMethod: grid interpolation method ('nearest' or 'linear').
%     
%  FUNCTION DEPENDENCIES
%  - None
%
%  LIBRARY DEPENDENCIES
%  - None
%  
%  FUNCTION CALLS
%  1. WaterProfile = initialiseWaterProfile()
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function WaterProfile = initialiseWaterProfile()

WaterProfile = struct('longitude',[],'latitude',[],'range',[],...
    'bearing',[],'depth',[],'temperature',[],'salinity',[],'soundspeed',[],...
    'density',[],'absorption',[],'period',[],'startPoint',[],'endPoint',[],...
    'maxRange',[],'rangeStep',[],'soundSpeedFormula',[],'densityFormula',[],...
    'absorptionFormula',[]);

