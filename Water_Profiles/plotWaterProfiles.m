function plotWaterProfiles(WaterProfiles,measure,varargin)

    % Check Number of Input Arguments
    narginchk(2,10)
    nVarargin = nargin - 2;
    if rem(nVarargin,2)
        error('Property and value input arguments must come in pairs')
    end
    
    % Input and Error Control
    [outDir,dataLims,maxDepth,prefix] = ...
        plotWaterProfiles_InputControl(WaterProfiles,measure,varargin);
    
    % Water Profiles
    plotProfiles(WaterProfiles,measure,maxDepth,dataLims,prefix,outDir);
    
end

function hfig = plotProfiles(WaterProfiles,measure,maxDepth,dataLims,prefix,outDir)

    % Variables
    nTransects = numel(WaterProfiles);
    period = WaterProfiles(1).period;
    
    % Grid Area
    [minLon,maxLon,minLat,maxLat] = boundaries([WaterProfiles.longitude],...
        [WaterProfiles.latitude]);
    distancePerDegree = 111.13; % km
    xwidth = distancePerDegree * below360(maxLon - minLon,'deg+') ...
        * cos(mean([WaterProfiles.latitude],'all')*pi/180);
    ywidth = (maxLat - minLat) * distancePerDegree;
    gridArea = xwidth * ywidth;
    
    % Measure Units
    if strcmpi(measure,'temperature')
        measureUnit = '°C';
    elseif strcmpi(measure,'salinity')
        measureUnit = 'ppt';
    elseif strcmpi(measure,'soundspeed')
        measureUnit = 'm/s';
    elseif strcmpi(measure,'density')
        measureUnit = 'kg/m^3';
    else % measure = 'absorption'
        measureUnit = 'dB/\lambda';
    end
    
    % Average Profile
    profilesData = [];
    for m = 1:nTransects % thin lines
        i1 = size(profilesData,1) + 1;
        i2 = i1 + size(WaterProfiles(m).(measure),1) - 1;
        profilesData(i1:i2,:) = WaterProfiles(m).(measure);
    end
    nProfiles = size(profilesData,1);
    profileMean = mean(profilesData,'omitnan');
    profileStd = std(profilesData,'omitnan');
    profileDepths = WaterProfiles(m).depth;
    isValid = ~isnan(profileMean);
    profileMean = profileMean(isValid);
    profileStd = profileStd(isValid);
    profileDepths = profileDepths(isValid);
    profileTop = profileMean + profileStd;
    profileBot = profileMean - profileStd;
    
    % Title Strings
    mainTitle = sprintf('\\bf\\fontsize{12}%s',strrep(prefix,'_','\_'));
    subTitle = sprintf('\\rm\\fontsize{10}%s, %0.0f km^2, %d profiles',...
        upperFirst(period),gridArea,nProfiles);
    
    % Create Figure
    hfig = figure;
    hold on  
    fill([profileBot,fliplr(profileTop)],...
        [profileDepths,fliplr(profileDepths)],'b','EdgeColor','none',...
        'FaceAlpha',0.2);
    plot(profileMean,profileDepths,'LineWidth',2,'Color','b');
    set(gca,'XAxisLocation','top','YAxisLocation','left','YDir','reverse');
    box on
    grid on
    axis([dataLims 0 maxDepth])
    pbaspect([1 2 1])
    xlabel(sprintf('\\fontsize{10}\\bf%s \\rm[%s]',upperFirst(measure),...
        measureUnit))
    ylabel('\fontsize{10}\bfDepth \rm[m]')
    set(gcf,'units','normalized','outerposition',[0 0.05 1 0.95])
    title({mainTitle;subTitle;''})
    legend({'Std','Avg'},'Location','NorthEast')
    xticks = get(gca,'XTick');
    xlim([min(xticks) max(xticks)]) % adjust x limits
    fileName = sprintf('%s_%sProfiles_%s_%0.0fkm2',strrep(prefix,' ',''),...
        upperFirst(measure),period,gridArea);
    filePath = fullfile(outDir,fileName);
    savefig(filePath)
    print(filePath,'-dpng','-r250')
    close(gcf)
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
    plotWaterProfiles_InputControl(WaterProfiles,measure,varargin)

    % Initialise Default Parameters
    outDir = fullfile(pwd,'WaterProfiles');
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
    if ~isWaterProfile(WaterProfiles(1))
        error('WATERPROFILES is not a valid water profiles structure')
    end
    measure_valid = {'temperature','salinity','soundspeed','density',...
        'absorption'};
    if ~ischar(measure) || ~any(strcmpi(measure,measure_valid))
        error(['MEASURE is not a valid character string (''temperature'','...
            '''salinity'',''soundspeed'',''density'', or ''absorption'')'])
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
        nTransects = length(WaterProfiles);
        for m = 1:nTransects
            iValid = any(~isnan(WaterProfiles(m).(measure)));
            maxDepthInTransects(m) = max(WaterProfiles(m).depth(iValid));
        end
        maxDepth = max(maxDepthInTransects);
    end
    
    % Set Data Limits
    if isempty(dataLims)  
        maxData = max([WaterProfiles.(measure)],[],'all');
        minData = min([WaterProfiles.(measure)],[],'all');
        dataWidth = maxData - minData;
        minData = minData - 1.3*dataWidth;
        maxData = maxData + 1.3*dataWidth;
        dataLims = [minData maxData];
    end
    
    % Set Output Directory
    if ~isfolder(outDir)
        mkdir(outDir)
    end
end

