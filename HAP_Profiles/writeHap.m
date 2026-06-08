% writeHap(r, c, d, a, z, filePath)
%
% DESCRIPTION
% Write input Hydro-Acoustic Parameters (HAP) profile (R,C,D,A,Z) to file 
% FILEPATH.
%
% INPUT ARGUMENTS
% - r: vector of ranges in m.
% - c: cell array of depth-dependent sound speed profiles. Each cell 
%   element corresponds to one range point.
% - d: cell array of depth-dependent density profiles. Each cell 
%   element corresponds to one range point.
% - c: cell array of depth-dependent absorption profiles. Each cell 
%   element corresponds to one range point.
% - z: cell array of depth vectors (positive). Each element corresponds 
%   to one environment range.
% - filePath: absolute path of the Hydro-Acoustic Parameters (HDA) file, 
%   including extension (.hap).
%
% OUTPUT ARGUMENTS
% - None

function writeHap(r, c, d, a, z, filePath)

% Check input
if ~isnumeric(r) || ~isvector(r) || ~all(diff(r))
    error('R must be a numeric stricty monotonically increasing vector.')
end
if ~iscell(c) || ~all(cellfun(@isnumeric, c)) || length(c) ~= length(c)
    error('C must be a cell array of same length as R, with each cell containing numeric arrays.')
end
if ~iscell(d) || ~all(cellfun(@isnumeric, d)) || length(d) ~= length(r)
    error('D must be a cell array of same length as R, with each cell containing numeric arrays.')
end
if ~iscell(a) || ~all(cellfun(@isnumeric, a)) || length(a) ~= length(r)
    error('A must be a cell array of same length as R, with each cell containing numeric arrays.')
end
if ~iscell(z) || ~all(cellfun(@isnumeric, z)) || length(z) ~= length(r)
    error('Z must be a cell array of same length as R, with each cell containing numeric arrays.')
end

% Create *.hap file
nRanges = length(r);
fid = fopen(filePath,'w');
if fid ~= -1
    for n = 1:nRanges
        % HAP profile for current range point
        r_n = r(n);
        c_n = c{n}(:);
        d_n = d{n}(:);
        a_n = a{n}(:);
        z_n = z{n}(:);

        % Remove NaNs
        isValid = ~isnan(c_n) & ~isnan(d_n) & ~isnan(a_n) & ~isnan(z_n);
        c_n = c_n(isValid);
        d_n = d_n(isValid);
        a_n = a_n(isValid);
        z_n = z_n(isValid);

        % Write current HAP profile
        nz = length(z_n);
        fprintf(fid,'%0.1f %d\r\n', r_n, nz);
        data = [z_n, c_n, d_n, a_n]';
        fprintf(fid,'%0.1f %0.1f %0.1f %0.1e\n', data);
    end
    fclose(fid);      
end
