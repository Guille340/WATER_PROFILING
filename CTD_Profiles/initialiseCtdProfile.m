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
%  - CtdProfile (level 1): one-element CTD profile structure with the fields
%    # latitude: geographic latitude of source location (deg).
%    # longitude: geographic longitude of source location (deg).
%    # period: time period over which the CTD profiles are calculated.
%      Valid options are 'yearly', 'summer', 'autumn', 'winter', 'fall', 
%      'january', 'february', 'march', 'april', 'may', 'june', 'july',
%      'august', 'september', 'october', 'november', 'december'.
%    # bearing: geographic angle of the transect (0 = North, 90 = East).
%    # Slices: see below.
%
%  - Slices (level 2): multi-element structure containing the vertical 
%    cross-section of the CTD profile at the specified bearing. Each 
%    element corresponds to one range point. Its fields are:
%    # range: horizontal distance from the source (m).
%    # Layers: see below.
%
%  - Layers (level 3): one-element structure containing the CTD profile at 
%    the specified range. It consists of fields:
%    # name: layer name ('water' always).
%    # isHalfSpace: TRUE if the layer is half space (TRUE always).
%    # depth: vector of profile depths, referred to the air-water 
%      interface (m).
%    # temperature: vector of temperatures at the specified depths (celsius).
%    # salinity: vector of salinities at the specified depths (ppt).
%    
%  FUNCTION DEPENDENCIES
%  - None
%
%  LIBRARY DEPENDENCIES
%  - None
%  
%  FUNCTION CALLS
%  1. CtdProfile = initialiseCtdProfile()
   
%  VERSION 2.1
%  Author: Guillermo Jimenez Arranz
%  Date: 27 Nov 2025
%  - Changed structure to include two substructures: Slices and Layers.
%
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

Layers = struct(...
    'name', [], ...
    'isHalfSpace', [], ...
    'depth', [], ...
    'temperature', [], ...
    'salinity', []);

Slices = struct(...
    'range', [], ...
    'Layers', Layers);

CtdProfile = struct(...
    'latitude', [], ...
    'longitude', [], ...
    'period', [], ...
    'bearing', [], ...
    'Slices', Slices);
