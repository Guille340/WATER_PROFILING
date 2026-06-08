function writeCtdProfiles(CtdProfiles, prefix, outDir)

% Error control
if ~isCtdProfile(CtdProfiles(1))
    error(['CTDPROFILES is not a valid conductivity-temperature-depth '...
        'profile structure.'])
end
if ~ischar(prefix) || any(ismember(prefix,'<>:"/\|?*'))
    warning('PREFIX is not a valid character string.')
end
if ~isValidWindowsPath(outDir)
    error('OUTDIR is not a valid character string.')
end

% Make folder
if ~isfolder(outDir) % if the specified directory does not exist...
    mkdir(outDir); % create new folder
end

nFiles = length(CtdProfiles);
for m = 1:nFiles   
    % Profiles
    nRanges = length(CtdProfiles(m).Slices);
    r = zeros(1, nRanges);
    z = repmat({[]}, 1, nRanges);
    t = repmat({[]}, 1, nRanges);
    s = repmat({[]}, 1, nRanges);
    for n = 1:nRanges    
        r(n) = CtdProfiles(m).Slices(n).range;
        z{n} = CtdProfiles(m).Slices(n).Layers(1).depth;
        t{n} = CtdProfiles(m).Slices(n).Layers(1).temperature;
        s{n} = CtdProfiles(m).Slices(n).Layers(1).salinity;
    end
    
    % Write to CTD file
    bearing = CtdProfiles(m).bearing;
    ctdName = sprintf('%s_b%0.3d.ctd', prefix, bearing);
    ctdPath = fullfile(outDir, ctdName);
    writeCtd(r, t, s, z, ctdPath)
end
