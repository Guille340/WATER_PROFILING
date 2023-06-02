function ProfilesAvg = averageWaterProfiles(Profiles, nEnv)

    % Variables
    maxRange = Profiles.maxRange;
    envStep = maxRange/nEnv;
    
    % Environment Ranges (central, start, end)
    r = envStep/2 : envStep : maxRange;
    r1 = 0 : envStep : maxRange - envStep;
    r2 = envStep : envStep : maxRange;
    
    % Process Average Profiles
    nTransects = length(Profiles);
    for m = 1:nTransects
        % Positions
        [lat, lon] = vincentyDirect(Profiles(m).latitude(1), ...
            Profiles(m).longitude(1), Profiles(m).bearing, r, ...
            'warning', false);
        [lat1, lon1] = vincentyDirect(Profiles(m).latitude(1), ...
            Profiles(m).longitude(1), Profiles(m).bearing, r1, ...
            'warning', false);
        [lat2, lon2] = vincentyDirect(Profiles(m).latitude(1), ...
            Profiles(m).longitude(1), Profiles(m).bearing, r2, ...
            'warning', false);
    
        % Parameters
        nDepths = length(Profiles(m).depth);
        temp = zeros(nEnv, nDepths);
        salt = zeros(nEnv, nDepths);
        c = zeros(nEnv, nDepths);
        rho = zeros(nEnv, nDepths);
        a = zeros(nEnv, nDepths);
        for n = 1:nEnv
            ind = Profiles(m).range >= r1(n) & Profiles(m).range < r2(n);
            temp(n,:) = median(Profiles(m).temperature(ind,:),'omitnan');
            salt(n,:) = median(Profiles(m).salinity(ind,:),'omitnan');
            c(n,:) = median(Profiles(m).soundspeed(ind,:),'omitnan');
            rho(n,:) = median(Profiles(m).density(ind,:),'omitnan');
            a(n,:) = median(Profiles(m).absorption(ind,:),'omitnan');
        end
    
        % Build ProfilesAvg Structure
        ProfilesAvg(m) = Profiles(m);
        ProfilesAvg(m).longitude = lon;
        ProfilesAvg(m).latitude = lat;
        ProfilesAvg(m).range = r;
        ProfilesAvg(m).temperature = temp;
        ProfilesAvg(m).salinity = salt;
        ProfilesAvg(m).soundspeed = c;
        ProfilesAvg(m).density = rho;
        ProfilesAvg(m).absorption = a;
        ProfilesAvg(m).startPoint = [lat1, lon1];
        ProfilesAvg(m).endPoint = [lat2, lon2];
        ProfilesAvg(m).rangeStep = envStep;
    end
end