%  HapProfile = initialiseHapProfile()
%
%  DESCRIPTION
%  Initialises a HAPPROFILE structure containing geographic positions, 
%  relative distances and angles, Hydro-Acoustic Parameter (HAP) data 
%  (sound speed, density, attenuation), and configuration information for 
%  a radial transect and its query points. The structure is initialised 
%  with empty values.
%
%  INPUT VARIABLES
%  - None
%
%  OUTPUT VARIABLES
%  - HapProfile: one-element water profile structure with the fields
%    # bearing: geographic angle of the transect (0 = North, 90 = East).
%    # range: vector of distances between each point in the transect and
%      the start of the transect [m]
%    # depth: vector of depths (common to all transect points) [m]
%    # soundSpeed: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] 
%      containing the temperature for each depth and point in a transect [m/s]
%    # density: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] 
%      containing the density for each depth and point in a transect [kg m-3]
%    # absorption: array of dimensions [LENGTH(DEPTH),NPOINTSINTRANSECT] 
%      containing the volume attenuation for each depth and point in a 
%      transect [db/wavelength]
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

function HapProfile = initialiseHapProfile()

HapProfile = struct(...
    'latitude', [], ...
    'longitude', [], ...
    'bearing', [], ...
    'range', [],...
    'depth', [],...
    'period', [],...
    'soundspeed', [],...
    'density', [],...
    'absorption', []);

