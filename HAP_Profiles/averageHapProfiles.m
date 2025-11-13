function ProfilesAvg = averageHapProfiles(Profiles, maxRange, nEnv)

    % Variables
    envStep = maxRange/nEnv;
    
    % Environment Ranges (central, start, end)
    r = envStep/2 : envStep : maxRange;
    r1 = 0 : envStep : maxRange - envStep;
    r2 = envStep : envStep : maxRange;
    
    % Process Average Profiles
    nTransects = length(Profiles);
    for m = 1:nTransects

        % Parameters
        nDepths = length(Profiles(m).depth);
        c = zeros(nEnv, nDepths);
        rho = zeros(nEnv, nDepths);
        a = zeros(nEnv, nDepths);
        for n = 1:nEnv
            ind = Profiles(m).range >= r1(n) & Profiles(m).range < r2(n);
            c(n,:) = median(Profiles(m).soundspeed(ind,:),'omitnan');
            rho(n,:) = median(Profiles(m).density(ind,:),'omitnan');
            a(n,:) = median(Profiles(m).absorption(ind,:),'omitnan');
        end
    
        % Build ProfilesAvg Structure
        ProfilesAvg(m).latitude = Profiles(m).latitude;
        ProfilesAvg(m).longitude = Profiles(m).longitude;
        ProfilesAvg(m).range = r;
        ProfilesAvg(m).depth = Profiles(m).depth;
        ProfilesAvg(m).period = Profiles(m).period;
        ProfilesAvg(m).soundspeed = c;
        ProfilesAvg(m).density = rho;
        ProfilesAvg(m).absorption = a;
    end
end