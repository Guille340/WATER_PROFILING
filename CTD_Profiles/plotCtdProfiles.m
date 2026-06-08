function plotCtdProfiles(CtdProfiles,measure,varargin)

    % Check Number of Input Arguments
    narginchk(2,10)
    nVarargin = nargin - 2;
    if rem(nVarargin,2)
        error('Property and value input arguments must come in pairs')
    end
    
    % Input and Error Control
    [outDir,dataLims,maxDepth,prefix] = ...
        plotCtdProfiles_InputControl(CtdProfiles, measure, varargin);

    % Temperature/Salinity Profiles
    plotProfiles(CtdProfiles,measure,maxDepth,dataLims,prefix,outDir);
    
end

function hfig = plotProfiles(CtdProfiles,measure,maxDepth,dataLims,prefix,outDir)

    % Variables
    nTransects = numel(CtdProfiles);
    nRanges = length(CtdProfiles(1).Slices);
    period = CtdProfiles(1).period;

    % Points in (lat,lon)
    latitudes = nan(nTransects,nRanges);
    longitudes = nan(nTransects,nRanges);
    for m = 1:nTransects
        r = [CtdProfiles(m).Slices.range];
        [latitudes(m,:),longitudes(m,:)] = vincentyDirect(CtdProfiles(m).latitude,...
            CtdProfiles(m).longitude, CtdProfiles(m).bearing, r, 'Warning', false);
    end
    
    % Grid Area
    [minLon,maxLon,minLat,maxLat] = boundaries(longitudes,latitudes);
    distancePerDegree = 111.13; % km
    xwidth = distancePerDegree * below360(maxLon - minLon,'deg+') ...
        * cos(mean(latitudes,'all')*pi/180);
    ywidth = (maxLat - minLat) * distancePerDegree;
    gridArea = xwidth * ywidth;
    
    % Measure Units
    measure = lower(measure);
    if strcmp(measure,'temperature')
        measureUnit = '°C';
    else % measure = 'salinity'
        measureUnit = 'ppt'; 
    end

    % Profile depths
    profileDepths = [];
    nTransects = length(CtdProfiles);
    for m = 1:nTransects
        nRanges = length(CtdProfiles(m).Slices);
        for n = 1:nRanges
            profileDepths = unique([CtdProfiles(m).Slices(n).Layers(1).depth; profileDepths]);
        end
    end
    
    % Measure profiles
    nDepths = length(profileDepths);
    profilesData = nan(nRanges, nDepths);
    for m = 1:nTransects
        nRanges = length(CtdProfiles(m).Slices);
        for n = 1:nRanges
            profilesData(n,:) = interp1(CtdProfiles(m).Slices(n).Layers(1).depth, ...
                CtdProfiles(m).Slices(n).Layers(1).(measure), ...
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
    plotCtdProfiles_InputControl(CtdProfiles,measure,varargin)

    % Initialise Default Parameters
    outDir = fullfile(pwd,'CtdProfiles');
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
    if ~isCtdProfile(CtdProfiles(1))
        error('CTDPROFILES is not a valid profiles structure')
    end
    measure_valid = {'temperature','salinity'};
    if ~ischar(measure) || ~any(strcmpi(measure,measure_valid))
        error(['MEASURE is not a valid character string. Valid options '...
            'are: ''temperature'' and ''salinity''.'])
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
        nTransects = length(CtdProfiles);
        for m = 1:nTransects
            nRanges = length(CtdProfiles(m).Slices);
            for n = 1:nRanges
                maxDepth = max([CtdProfiles(m).Slices(n).Layers(1).depth; maxDepth]);
            end
        end
    end

    % Set Data Limits
    if isempty(dataLims)
        maxData = 0;
        minData = Inf;
        nTransects = length(CtdProfiles);
        for m = 1:nTransects
            nRanges = length(CtdProfiles(m).Slices);
            for n = 1:nRanges
                maxData = max([CtdProfiles(m).Slices(n).Layers(1).(measure); maxData]);
                minData = min([CtdProfiles(m).Slices(n).Layers(1).(measure); minData]);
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

