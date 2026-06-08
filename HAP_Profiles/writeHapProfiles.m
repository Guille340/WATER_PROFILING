function writeHapProfiles(HapProfiles, prefix, outDir)

% Error control
if ~isHapProfile(HapProfiles(1))
    error('HAPPROFILES is not a valid hydroacoustic profile structure.')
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

nFiles = length(HapProfiles);
for m = 1:nFiles   
    % Profiles
    nRanges = length(HapProfiles(m).Slices);
    r = zeros(1, nRanges);
    z = repmat({[]}, 1, nRanges);
    c = repmat({[]}, 1, nRanges);
    d = repmat({[]}, 1, nRanges);
    a = repmat({[]}, 1, nRanges);
    for n = 1:nRanges    
        r(n) = HapProfiles(m).Slices(n).range;
        z{n} = HapProfiles(m).Slices(n).Layers(1).depth;
        c{n} = HapProfiles(m).Slices(n).Layers(1).soundspeed;
        d{n} = HapProfiles(m).Slices(n).Layers(1).density;
        a{n} = HapProfiles(m).Slices(n).Layers(1).absorption;
    end
    
    % Write to HAP file
    bearing = HapProfiles(m).bearing;
    hapName = sprintf('%s_b%0.3d.hap', prefix, bearing);
    hapPath = fullfile(outDir, hapName);
    writeHap(r, c, d, a, z, hapPath)
end
