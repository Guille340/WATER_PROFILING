% writeBty(r, t, s, z, filePath)
%
% DESCRIPTION
% Write input CTD profile (R,T,S,Z) to file FILEPATH.
%
% INPUT ARGUMENTS
% - r: vector of environment ranges in m.
% - t: cell array of depth-dependent temperature profiles. Each cell 
%   element corresponds to one environment range.
% - s: cell array of depth-dependent salinity profiles. Each cell 
%   element corresponds to one environment range. 
% - z: cell array of depth vectors (positive). Each element corresponds 
%   to one environment range.
% - filePath: absolute path of the CTD file, including extension (.ctd).
%
% OUTPUT ARGUMENTS
% - None

function writeCtd(r, t, s, z, filePath)

% Check input
if ~isnumeric(r) || ~isvector(r) || ~all(diff(r))
    error('R must be a numeric stricty monotonically increasing vector.')
end
if ~iscell(t) || ~all(cellfun(@isnumeric, t)) || length(t) ~= length(r)
    error('T must be a cell array of same length as R, with each cell containing numeric arrays.')
end
if ~iscell(s) || ~all(cellfun(@isnumeric, s)) || length(s) ~= length(r)
    error('S must be a cell array of same length as R, with each cell containing numeric arrays.')
end
if ~iscell(z) || ~all(cellfun(@isnumeric, z)) || length(z) ~= length(r)
    error('Z must be a cell array of same length as R, with each cell containing numeric arrays.')
end

% Create *.ctd file
nRanges = length(r);
fid = fopen(filePath,'w');
if fid ~= -1
    for n = 1:nRanges
        % CTD profile for current environment
        r_n = r(n);
        t_n = t{n}(:);
        s_n = s{n}(:);
        z_n = z{n}(:);

        % Remove NaNs
        isValid = ~isnan(t_n) & ~isnan(s_n);
        t_n = t_n(isValid);
        s_n = s_n(isValid);
        z_n = z_n(isValid);
        
        % Write current CTD profile
        nz = length(z_n);
        fprintf(fid,'%0.1f %d\r\n', r_n, nz);
        data = [z_n, t_n, s_n]';
        fprintf(fid,'%0.1f %0.1f %0.1f\n', data);
    end
    fclose(fid);      
end
