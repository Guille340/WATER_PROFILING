% [r, t, s, z, fstatus] = readCtd(filePath)
%
% DESCRIPTION
% Read input CTD file FILEPATH to output variables R (environment range),
% T (temperature), S (salinity), and Z (depth). R is a numeric vector and 
% T, S, Z are cell arrays with as many elements as ranges are in R.
%
% INPUT ARGUMENTS
% - filePath: absolute path of the CTD file, including extension (.ctd).
%
% OUTPUT ARGUMENTS
% - r: vector of environment ranges in m.
% - t: cell array of depth-dependent temperature profiles. Each cell 
%   element corresponds to one environment range.
% - s: cell array of depth-dependent salinity profiles. Each cell 
%   element corresponds to one environment range. 
% - z: cell array of depth vectors (positive). Each element corresponds 
%   to one environment range.
% - fstatus: reading status of the file.
%   ¬ -1: the file could not be read.
%   ¬  0: the file could be read but the format of the CTD file is incorrect.
%   ¬  1: the file could be read and the format of the CTD file is correct.
%
% WATER FILE FORMAT (.ctd)
% 
% ### Format ###
%
% <ENVRANGE_(1)> <NDEPTHS_(1)>
% <DEPTH_(1)> <TEMPERATURE_(1)> <SALINITY_(1)>
% <DEPTH_(2)> <TEMPERATURE_(2)> <SALINITY_(2)>
% … [repeat for each depth for the current environment]
% <DEPTH_(<NDEPTHS_(1))> <TEMPERATURE_(NDEPTHS_(1))> <SALINITY_(NDEPTHS_(1))>
% <ENVRANGE_(2)> <NDEPTHS_(2)>
% <DEPTH_(1)> <TEMPERATURE_(1)> <SALINITY_(1)>
% <DEPTH_(2)> <TEMPERATURE_(2)> <SALINITY_(2)>
% … [repeat for each depth for the current environment]
% <DEPTH_(NDEPTHS_(2))> <TEMPERATURE_(NDEPTHS_(2))> <SALINITY_(NDEPTHS_(2))>
% 
% … [repeat for each environment]
% 
% <ENVRANGE_(NENVS)> <NDEPTHS_(NENVS)>
% <DEPTH_(1)> <TEMPERATURE_(1)> <SALINITY_(1)>
% <DEPTH_(2)> <TEMPERATURE_(2)> <SALINITY_(2)>
% … [repeat for each depth for the current environment]
% <DEPTH_(NDEPTHS_(NENVS))> <TEMPERATURE_(NDEPTHS_(NENVS))> <SALINITY_(NDEPTHS_(NENVS))>
%
% ### Explanation of Variables ###
%
% <ENVRANGE_(M)>: environment range of index M.
% <NDEPTHS_(M)>: number of depths in current environment range of index M.
% <DEPTH_(N)>: depth below water surface of index N in current environment.
% <TEMPERATURE_(N)>: temperature at <DEPTH_(N)> in current environment.
% <SALINITY_(N)>: salinity at <DEPTH_(N)> in current environment.
% (NENVS): total number of environments in .ctd file.
%
% ### Example of .ctd Format ###
%
%     0 3		    Line 1
%     0 20 35.0	    Line 2
%     25 18 34.9	Line 3
%     50 15 34.7	Line 4
%     100 5		    Line 5
%     0 19.5 35.0	Line 6
%     10 17.8 34.8	Line 7
%     20 17.5 34.7	Line 8
%     30 17.3 34.6	Line 9
%     40 17.0 34.4	Line 10
% 
% Lines 1-4: environment 1 (range 0 m)
% ~ Line 1: header of environment 1 (range 0 m, 3 depths)
% ~ Lines 2-4: body of environment 1 (3 depths)
% 
% Lines 5-10: environment 2 (range 100 m)
% ~ Line 5: header of environment 2 (range 100 m, 5 depths)
% ~ Lines 6-10: body of environment 2 (4 depths)

function [r, t, s, z, fstatus] = readCtd(filePath)

% Open the .ctd file in 'read' mode
fid = fopen(filePath,'r');
fstatus = -1;

% Initialise profile to empty arrays
r = [];
t = [];
s = [];
z = [];

if fid ~= -1

    % Initialise variables
    fstatus = 1;
    cnt = 1;

    % Read and check header of first environment
    line = fgetl(fid);
    if line ~= -1 % not end of file
        % Read header
        tokens = strsplit(strtrim(line));
        header = str2double(tokens);
    
        % Check number of elements in header
        nelem = sum(~isnan(header));
        if nelem ~= 2
            fstatus = 0;
        end
    end

    % Early end of file (nlayers higher than real)
    if feof(fid)
        fstatus = 0;
    end

    % Read file recursively
    while ~feof(fid) && fstatus

        % Extract data for current environment
        nlayers = header(2);
        data = zeros(nlayers, 3);
        for m = 1:nlayers
            line = fgetl(fid);
            if line ~= -1 % no early end of file
                % Read layer
                tokens = strsplit(strtrim(line));
                layer = str2double(tokens);

                % Check number of elements in layer
                nelem = sum(~isnan(layer));
                if nelem == 3
                    data(m,:) = layer;
                else
                    fstatus = 0;
                    break
                end
            else % early end of file
                fstatus = 0;
                break
            end
        end

        if fstatus
            % Store data
            r(cnt) = header(1);
            z{cnt} = data(:,1);
            t{cnt} = data(:,2);
            s{cnt} = data(:,3);
    
            % Read and check header of next environment
            line = fgetl(fid);
            if line ~= -1 % not end of file
                % Read header
                tokens = strsplit(strtrim(line));
                header = str2double(tokens);
    
                % Check number of elements in header
                nelem = sum(~isnan(header));
                if nelem ~= 2
                    fstatus = 0;
                end
    
                % Increase count
                cnt = cnt + 1;
            end
        end
    end
    % If end of file not reached (nlayers lower than real)
    if ~feof(fid)
        fstatus = 0;
    end

    % Close file
    fclose(fid);
end