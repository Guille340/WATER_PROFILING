function WaterProfiles = getWaterProfiles(TempProfiles,SaltProfiles,varargin)

% PROPERTIES
% - densityFormula
% - soundspeedFormula
% - absorptionFormula

% OUTPUT STRUCTURE
% - longitude
% - latitude
% - maxRange
% - range
% - bearing
% - depth
% - temperature
% - salinity
% - soundSpeed
% - density
% - absorption

% TODO
% - Create function getWaterProfiles
% - Combine function ctdProfiles into getCtdProfiles, and function
%   depthProfiles into getDepthProfiles.
% - Reorganise output structure from getDepthProfiles to be consistent with
%   that from getCtdProfiles and getWaterProfiles
% - Remove plotCtdProfiles from ctdProfiles and plotBathymetryProfiles
%   from depthProfiles.
% - Create function plotWaterProfiles. Include grid plotting section and
%   profile plotting section. For the grid plotting, the user can select
%   the grid limits (if not, grid limits are adjusted to the profiles).
% - Update structure CtdProfiles to eliminate some of the fields in Config
%   that are redundant.
