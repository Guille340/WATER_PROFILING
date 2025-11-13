% [r, c, d, a, z, fstatus] = readHap(filePath)
%
% DESCRIPTION
% Read input Hydro-Acoustic Parameters (HAP) file FILEPATH to output 
% variables R (environment range), C (sound speed in m s-1), D (density 
% in kg m-3),  A (absorption in dB wavelength-1), and Z (depth in m). 
% R is a numeric vector and C, D, A, Z are cell arrays with as many 
% elements as ranges are in R.
%
% INPUT ARGUMENTS
% - filePath: absolute path of the Hydro-Acoustic Parameters (HAP) file, 
%   including extension (.hap).
%
% OUTPUT ARGUMENTS
% - r: vector of ranges in m.
% - c: cell array of depth-dependent sound speed profiles. Each cell 
%   element corresponds to one range point.
% - d: cell array of depth-dependent density profiles. Each cell 
%   element corresponds to one range point.
% - c: cell array of depth-dependent absorption profiles. Each cell 
%   element corresponds to one range point.
% - z: cell array of depth vectors (positive). Each element corresponds 
%   to one environment range.
% - fstatus: reading status of the file.
%   ¬ -1: the file could not be read.
%   ¬  0: the file could be read but the format of the HAP file is incorrect.
%   ¬  1: the file could be read and the format of the HAP file is correct.
%
% HYDRO-ACOUSTIC PARAMETERS FILE FORMAT (.hap)
% 
% ### Format ###
%
% <RANGE_(1)> <NDEPTHS_(1)>
% <DEPTH_(1)> <SOUNDSPEED_(1)> <DENSITY_(1)> <ABSORPTION_(1)>
% <DEPTH_(2)> <SOUNDSPEED_(2)> <DENSITY_(2)> <ABSORPTION_(2)>
% … [repeat for each depth for the current range point]
% <DEPTH_(<NDEPTHS_(1))> <SOUNDSPEED_(NDEPTHS_(1))> <DENSITY_(NDEPTHS_(1))> <ABSORPTION_(NDEPTHS_(1))>
% <RANGE_(2)> <NDEPTHS_(2)>
% <DEPTH_(1)> <SOUNDSPEED_(1)> <DENSITY_(1)> <ABSORPTION_(1)>
% <DEPTH_(2)> <SOUNDSPEED_(2)> <DENSITY_(2)> <ABSORPTION_(2)>
% … [repeat for each depth for the current range point]
% <DEPTH_(<NDEPTHS_(2))> <SOUNDSPEED_(NDEPTHS_(2))> <DENSITY_(NDEPTHS_(2))> <ABSORPTION_(NDEPTHS_(2))>
% 
% … [repeat for each environment]
% 
% <RANGE_(NRANGES)> <NDEPTHS_(NRANGES)>
% <DEPTH_(1)> <SOUNDSPEED_(1)> <DENSITY_(1)> <ABSORPTION_(1)>
% <DEPTH_(2)> <SOUNDSPEED_(2)> <DENSITY_(2)> <ABSORPTION_(2)>
% … [repeat for each depth for the current range point]
% <DEPTH_(<NDEPTHS_(NRANGES))> <SOUNDSPEED_(NDEPTHS_(NRANGES))> <DENSITY_(NDEPTHS_(NRANGES))> <ABSORPTION_(NDEPTHS_(NRANGES))>
%
% ### Explanation of Variables ###
%
% <RANGE_(M)>: range point of index M.
% <NDEPTHS_(M)>: number of depths in current range of index M.
% <DEPTH_(N)>: depth below water surface of index N in current range point.
% <SOUNDSPEED_(N)>: sound speed at <DEPTH_(N)> in current range point.
% <DENSITY_(N)>: density at <DEPTH_(N)> in current range point.
% <ABSORPTION_(N)>: absorption at <DEPTH_(N)> in current range point.
% (NRANGES): total number of ranges in .hap file.
%
% ### Example of .hap Format ###
%
%     0 3		                Line 1
%     0 1500.0 1024.0 3.0e-4	Line 2
%     25 1505.0 1024.2 3.1e-4	Line 3
%     50 1510.0 1024.4 3.2e-4	Line 4
%     100 5		                Line 5
%     0 1495.0 1023.9 3.0e-4	Line 6
%     10 1500.0 1024.0 3.0e-4	Line 7
%     20 1500.0 1024.0 3.0e-4	Line 8
%     30 1500.0 1024.0 3.0e-4	Line 9
%     40 1505.0 1024.2 3.0e-4	Line 10
% 
% Lines 1-4: range point 1 (range 0 m)
% ~ Line 1: header of range point 1 (range 0 m, 3 depths)
% ~ Lines 2-4: body of range point 1 (3 depths)
% 
% Lines 5-10: range point 2 (range 100 m)
% ~ Line 5: header of range point 2 (range 100 m, 5 depths)
% ~ Lines 6-10: body of range point 2 (4 depths)

function [r, c, d, a, z, fstatus] = readHap(filePath)

% Open the .ctd file in 'read' mode
fid = fopen(filePath,'r');
fstatus = -1;

% Initialise profile to empty arrays
r = [];
c = [];
d = [];
a = [];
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
        data = zeros(nlayers, 4);
        for m = 1:nlayers
            line = fgetl(fid);
            if line ~= -1 % no early end of file
                % Read layer
                tokens = strsplit(strtrim(line));
                layer = str2double(tokens);

                % Check number of elements in layer
                nelem = sum(~isnan(layer));
                if nelem == 4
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
            c{cnt} = data(:,2);
            d{cnt} = data(:,3);
            a{cnt} = data(:,4);
    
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