%  woaVer = woaVersion(filePath)
%
%  DESCRIPTION
%  Returns the version WOAVER of the World Ocean Atlas (WOA) that the NetCDF
%  file in FILEPATH belongs to.
%
%  INPUT VARIABLES
%  - filePath: absolute path of a WOA NetCDF file.
%
%  OUTPUT VARIABLES
%  - woaVer
%
%  INTERNALLY CALLED FUNCTIONS
%  - None
%
%  FUNCTION CALLS
%  1. woaVer = woaVersion(filePath)
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function woaVer = woaVersion(filePath)

% Error Control
if ~isfile(filePath)
    error('FILEPATH is not a valid file path')
end

% Load NetCDF File
finfo = ncinfo(filePath);

% Extract WOA Version
woa_verstrs = {'world ocean atlas 09','world ocean atlas 2013',...
    'world ocean atlas 2018', 'world ocean atlas 2023'};
woa_vernums = [2009, 2013, 2018, 2023];
iTitle = strcmpi({finfo.Attributes.Name},'title');
fileTitle = lower(finfo.Attributes(iTitle).Value);
nVersions = length(woa_verstrs);
woaVer = NaN;
for m = 1:nVersions
    ind = strfind(fileTitle,woa_verstrs{m});
    if ~isempty(ind)
        woaVer = woa_vernums(m);
    end 
end