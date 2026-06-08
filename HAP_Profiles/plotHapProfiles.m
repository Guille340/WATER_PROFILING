function plotHapProfiles(HapProfiles,measure,varargin)

    % Check Number of Input Arguments
    narginchk(2,10)
    nVarargin = nargin - 2;
    if rem(nVarargin,2)
        error('Property and value input arguments must come in pairs')
    end
    
    % Input and Error Control
    [outDir,dataLims,maxDepth,prefix] = ...
        plotHapProfiles_InputControl(HapProfiles,measure,varargin);
    
    % HAP Profiles
    plotProfiles(HapProfiles,measure,maxDepth,dataLims,prefix,outDir);
    
end

function hfig = plotProfiles(HapProfiles,measure,maxDepth,dataLims,prefix,outDir)

    % Variables
    nTransects = numel(HapProfiles);
    nRanges = length(HapProfiles(1).Slices); % same ranges for all transects
    period = HapProfiles(1).period;

    % Points in (lat,lon)
    latitudes = nan(nTransects,nRanges);
    longitudes = nan(nTransects,nRanges);
    for m = 1:nTransects
        r = [HapProfiles(m).Slices.range];
        [latitudes(m,:),longitudes(m,:)] = vincentyDirect(HapProfiles(m).latitude,...
            HapProfiles(m).longitude, HapProfiles(m).bearing, r, 'Warning', false);
    end
    
    % Grid Area
    [minLon,maxLon,minLat,maxLat] = boundaries(longitudes,latitudes);
    distancePerDegree = 111.13; % km
    xwidth = distancePerDegree * below360(maxLon - minLon,'deg+') ...
        * cos(mean(latitudes,'all')*pi/180);
    ywidth = (maxLat - minLat) * distancePerDegree;
    gridArea = xwidth * ywidth;
    
    % Measure Units
    if strcmpi(measure,'soundspeed')
        measureUnit = 'm/s';
    elseif strcmpi(measure,'density')
        measureUnit = 'kg/m^3';
    else % measure = 'absorption'
        measureUnit = 'dB/\lambda';
    end

    % Profile depths
    profileDepths = [];
    nTransects = length(HapProfiles);
    for m = 1:nTransects
        nRanges = length(HapProfiles(m).Slices);
        for n = 1:nRanges
            profileDepths = unique([HapProfiles(m).Slices(n).Layers(1).depth; profileDepths]);
        end
    end

    % Measure profiles
    nDepths = length(profileDepths);
    profilesData = nan(nRanges, nDepths);
    for m = 1:nTransects
        nRanges = length(HapProfiles(m).Slices);
        for n = 1:nRanges
            profilesData(n,:) = interp1(HapProfiles(m).Slices(n).Layers(1).depth, ...
                HapProfiles(m).Slices(n).Layers(1).(measure), ...
                profileDepths, 'nearest', NaN);
        end
    end

    % Average profiles
    nProfiles = size(profilesData,1);
    profileMean = mean(profilesData, 'omitnan');
    profilePerc = prctile(profilesData,[5 50 95])';
    isValid = ~isnan(profileMean);
    profilePerc = profilePerc(isValid,:);
    profileMean = profileMean(isValid);
    profileDepths = profileDepths(isValid);
    
    % Create Figure
    hfig = figure;
    hold on  
    fill([profilePerc(:,1); flipud(profilePerc(:,3))],...
        [profileDepths; flipud(profileDepths)],'b','EdgeColor','none',...
        'FaceAlpha',0.2);
    plot(profileMean,profileDepths,'LineWidth',2,'Color','b');
    
    % Dimensions and aspect
    axis([dataLims 0 maxDepth])
    pbaspect([1 2 1])
    set(gca,'XAxisLocation','top','YAxisLocation','left','YDir','reverse');
    set(gca,'FontSize',15)
    set(gcf,'units','normalized','position',[0.35 0.10 0.3 0.80])
    xticks = get(gca,'XTick');
    xlim([min(xticks) max(xticks)]) % adjust x limits
    box on
    grid on

    % Title
    mainTitle = sprintf('\\bf\\fontsize{15}%s',strrep(prefix,'_','\_'));
    subTitle = sprintf('\\rm\\fontsize{13}%s, %0.0f km^2, %d profiles',...
        upperFirst(period),gridArea,nProfiles);
    title({mainTitle;subTitle;''})
    
    % Labels
    xlabel(sprintf('%s \\rm[%s]',upperFirst(measure),...
        measureUnit), 'FontSize', 15)
    ylabel('Depth \rm[m]', 'FontSize', 15)
    
    % Legend
    legend({'Mean','5-95^{th} pct'},'Location','NorthEast','FontSize',13)
    
    % Save
    fileName = sprintf('%s_%sProfiles_%s_%0.0fkm2',strrep(prefix,' ',''),...
        upperFirst(measure),period,gridArea);
    filePath = fullfile(outDir,fileName);
    savefig(filePath)
    print(filePath,'-dpng','-r250')
    close(hfig)
end

function y = upperFirst(x)

    x = split(x);
    for m = 1:length(x)
        x{m}(1) = upper(x{m}(1));
    end
    y = join(x);
    y = y{1};
    
end

function [outDir,dataLims,maxDepth,prefix] = ...
    plotHapProfiles_InputControl(HapProfiles,measure,varargin)

    % Initialise Default Parameters
    outDir = fullfile(pwd,'HapProfiles');
    dataLims = [];
    maxDepth = [];
    prefix = '';

    % Retrieve Input Variables
    varargin = varargin{1};
    nVarargin = length(varargin);
    for m = 1:2:nVarargin
        inputProperty = lower(varargin{m}); % case insensitive
        inputProperties = lower({'OutputDir','DataLimits','MaxDepth','Prefix'});
        if ~ismember(inputProperty,inputProperties)
            error('Invalid input property')
        else
            switch inputProperty
                case 'outputdir'
                    outDir = varargin{m+1};
                case 'datalimits'
                    dataLims = varargin{m+1};
                case 'maxdepth'
                    maxDepth = varargin{m+1};
                case 'prefix'
                    prefix = varargin{m+1};
            end
        end
    end

    % Error Control (general)
    if ~isHapProfile(HapProfiles(1))
        error('HAPPROFILES is not a valid hydroacoustic parameters profiles structure')
    end
    measure_valid = {'soundspeed','density','absorption'};
    if ~ischar(measure) || ~any(strcmpi(measure,measure_valid))
        error(['MEASURE is not a valid character string. Valid options '...
            'are: ''soundspeed'', ''density'', or ''absorption''.'])
    end
    
    % Error Control (variable input arguments)
    if ~isempty(dataLims) && (~isnumeric(dataLims) ...
            || numel(size(dataLims)) ~= 2)
        dataLims = [];
        warning(['DATALIMS must be a two-element numeric vector. '...
            'DATALIMS will be fit to the extent of the data.'])
    end
    if ~isempty(maxDepth) && (~isnumeric(maxDepth) ...
            || ~isscalar(maxDepth) || maxDepth <= 0)
        maxDepth = [];
        warning(['MAXDEPTH must be a positive number. MAXDEPTH will be '...
            'fit to extent of the data.'])
    end
    if ~ischar(prefix)
        prefix = '';
        warning(['PREFIX must be a character string. No prefix will be '...
            'used (PREFIX = '''')'])
    end
    
    % Set Measure
    measure = lower(measure);
    
    % Set Depth Limits
    if isempty(maxDepth)
        maxDepth = 0;
        nTransects = length(HapProfiles);
        for m = 1:nTransects
            nRanges = length(HapProfiles(m).Slices);
            for n = 1:nRanges
                maxDepth = max([HapProfiles(m).Slices(n).Layers(1).depth; maxDepth]);
            end
        end
    end
    
    % Set Data Limits
    if isempty(dataLims)
        maxData = 0;
        minData = Inf;
        nTransects = length(HapProfiles);
        for m = 1:nTransects
            nRanges = length(HapProfiles(m).Slices);
            for n = 1:nRanges
                maxData = max([HapProfiles(m).Slices(n).Layers(q).(measure); maxData]);
                minData = min([HapProfiles(m).Slices(n).Layers(q).(measure); minData]);
            end
        end
        dataWidth = max(maxData - minData, 0.1); % data range of at least 0.1 units
        minData = minData - 1.3*dataWidth;
        maxData = maxData + 1.3*dataWidth;
        dataLims = [minData maxData];
    end
    
    % Set Output Directory
    if ~isfolder(outDir)
        mkdir(outDir)
    end
end

