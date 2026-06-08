function HapProfilesAvg = averageHapProfiles(HapProfiles, envRangeStep, maxRange)

    % Environment Ranges (start, end)
    maxEnvRange = ceil(maxRange/envRangeStep) * envRangeStep;
    r1 = 0 : envRangeStep : maxEnvRange - envRangeStep;
    r2 = envRangeStep : envRangeStep : maxEnvRange;
    nEnv = length(r1);

    % Process Average HapProfiles
    nTransects = length(HapProfiles);
    HapProfilesAvg = repmat(initialiseHapProfile(), nTransects, 1);
    for m = 1:nTransects

        % Populate average HAP structure (general)
        HapProfilesAvg(m).latitude = HapProfiles(m).latitude;
        HapProfilesAvg(m).longitude = HapProfiles(m).longitude;
        HapProfilesAvg(m).period = HapProfiles(m).period;
        HapProfilesAvg(m).bearing = HapProfiles(m).bearing;

        % Parameters
        isValid = false(nEnv, 1);
        for n = 1:nEnv

            % Ranges in environment
            r = [HapProfiles(m).Slices.range];
            iRanges = find(r >= r1(n) & r < r2(n));
            r_n = r(iRanges);

            % Vector of valid (non-empty) environments
            isValid(n) = ~isempty(iRanges);

            % Depths in environment
            z_n = [];
            for k = iRanges
                z_n = unique([HapProfiles(m).Slices(k).Layers(1).depth; z_n]);
            end

            % Environment-averaged parameters
            nDepthsInEnv = length(z_n);
            nRangesInEnv = length(r_n);
            name_n = {''};
            isHalfSpace_n = false;
            c_n = nan(nDepthsInEnv, nRangesInEnv);
            d_n = nan(nDepthsInEnv, nRangesInEnv);
            a_n = nan(nDepthsInEnv, nRangesInEnv);
            for k = iRanges
                % Layer name
                name_n{1,k} = HapProfiles(m).Slices(k).Layers(1).name;

                % Half space flag
                isHalfSpace_n(1,k) = HapProfiles(m).Slices(k).Layers(1).isHalfSpace;

                % Depth vector for current range
                z = HapProfiles(m).Slices(k).Layers(1).depth;

                % Sound speed for current environment
                c = HapProfiles(m).Slices(k).Layers(1).soundspeed;
                c_n(:,k) = interp1(z, c, z_n, 'nearest', NaN);

                % Density for current environment
                d = HapProfiles(m).Slices(k).Layers(1).density;
                d_n(:,k) = interp1(z, d, z_n, 'nearest', NaN);

                % Absorption for current environment
                a = HapProfiles(m).Slices(k).Layers(1).absorption;
                a_n(:,k) = interp1(z, a, z_n, 'nearest', NaN);
            end
            name_n = name_n{1}; % layer name is constant
            isHalfSpace_n = isHalfSpace_n(1); % layer half space flag is constant
            c_n = median(c_n, 2, 'omitnan');
            d_n = median(d_n, 2, 'omitnan');
            a_n = median(a_n, 2, 'omitnan');

            % Populate average HAP structure (slices)
            HapProfilesAvg(m).Slices(n,1).range = r1(n);
            HapProfilesAvg(m).Slices(n,1).Layers(1).name = name_n;
            HapProfilesAvg(m).Slices(n,1).Layers(1).isHalfSpace = isHalfSpace_n;
            HapProfilesAvg(m).Slices(n,1).Layers(1).depth = z_n;
            HapProfilesAvg(m).Slices(n,1).Layers(1).soundspeed = c_n;
            HapProfilesAvg(m).Slices(n,1).Layers(1).density = d_n;
            HapProfilesAvg(m).Slices(n,1).Layers(1).absorption = a_n;

            % % Vector of valid (non-empty) ranges
            % isValid(n) = ~isempty(c_n) && ~isempty(d_n) && ~isempty(a_n);  
        end

        % Populate out-of-bounds data with nearest neighbour
        iValid = find(isValid);
        if length(iValid) > 1 % replicate closest valid ranges
            idx = interp1(iValid, iValid, 1:nEnv, 'nearest', 'extrap');
        elseif isscalar(iValid) % replicate only valid range
            idx = iValid * ones(nEnv, 1);
        else % no changes
            idx = 1:nEnv;
        end
        for n = 1:nEnv
            HapProfilesAvg(m).Slices(n,1).Layers(1).name = ...
                HapProfilesAvg(m).Slices(idx(n)).Layers(1).name;
            HapProfilesAvg(m).Slices(n,1).Layers(1).isHalfSpace = ...
                HapProfilesAvg(m).Slices(idx(n)).Layers(1).isHalfSpace;
            HapProfilesAvg(m).Slices(n,1).Layers(1).depth = ...
                HapProfilesAvg(m).Slices(idx(n)).Layers(1).depth;
            HapProfilesAvg(m).Slices(n,1).Layers(1).soundspeed = ...
                HapProfilesAvg(m).Slices(idx(n)).Layers(1).soundspeed;
            HapProfilesAvg(m).Slices(n,1).Layers(1).density = ...
                HapProfilesAvg(m).Slices(idx(n)).Layers(1).density;
            HapProfilesAvg(m).Slices(n,1).Layers(1).absorption = ...
                 HapProfilesAvg(m).Slices(idx(n)).Layers(1).absorption;
        end
    end

end