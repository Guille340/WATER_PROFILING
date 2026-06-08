function CtdProfiles = readCtdProfiles(filePaths, latitude, longitude, bearings, period)

% Build CTD profile structure from .ctd file
nFiles = length(filePaths);
CtdProfiles = repmat(initialiseCtdProfile(), nFiles, 1);
for m = 1:nFiles

    % Read current CTD file
    [r, t, s, z, fstatus] = readCtd(filePaths{m});

    if fstatus == 1

        % Populate temperature profiles structure
        nRanges = length(r);
        for n = 1:nRanges
            % Water layer
            Layers(1).name = 'water';
            Layers(1).isHalfSpace = false;
            Layers(1).depth = z{n}(:);
            Layers(1).temperature = t{n}(:);
            Layers(1).salinity = s{n}(:);
   
            % Horizontal transect
            Slices(n,1).range = r(n);
            Slices(n,1).Layers = Layers;
        end
        CtdProfiles(m).latitude = latitude; % geodetic vertical positions in transect m
        CtdProfiles(m).longitude = longitude; %#ok<*AGROW> % geodetic horizontal positions in transect m
        CtdProfiles(m).period = period;
        CtdProfiles(m).bearing = bearings(m);
        CtdProfiles(m).Slices = Slices;
    end
end



