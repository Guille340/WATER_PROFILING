function HapProfiles = readHapProfiles(filePaths, latitude, longitude, bearings, period)

% Build HAP profile structure from .hap file
nFiles = length(filePaths);
HapProfiles = repmat(initialiseHapProfile(), nFiles, 1);
for m = 1:nFiles

    % Read current CTD file
    [r, c, d, a, z, fstatus] = readHap(filePaths{m});

    if fstatus == 1

        % Populate temperature profiles structure
        nRanges = length(r);
        for n = 1:nRanges
            % Water layer
            Layers(1).name = 'water';
            Layers(1).isHalfSpace = false;
            Layers(1).depth = z{n}(:);
            Layers(1).soundspeed = c{n}(:);
            Layers(1).density = d{n}(:);
            Layers(1).absorption = a{n}(:);
   
            % Horizontal transect
            Slices(n,1).range = r(n);
            Slices(n,1).Layers = Layers;
        end
        HapProfiles(m).latitude = latitude; % geodetic vertical positions in transect m
        HapProfiles(m).longitude = longitude; %#ok<*AGROW> % geodetic horizontal positions in transect m
        HapProfiles(m).period = period;
        HapProfiles(m).bearing = bearings(m);
        HapProfiles(m).Slices = Slices;
    
    end
end



