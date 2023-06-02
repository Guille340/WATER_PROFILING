function plotCtdProfiles(CtdProfiles,varargin)

    % Check Number of Input Arguments
    narginchk(1,15)
    nVarargin = nargin - 1;
    if rem(nVarargin,2)
        error('Property and value input arguments must come in pairs')
    end
    
    % Input and Error Control
    [fileDir,outDir,gridLims,dataLims,gridDepth,maxDepth,prefix] = ...
        plotCtdProfiles_InputControl(CtdProfiles,varargin);
    
    % 2D Temperature/Salinity & Transects
    if ~isempty(fileDir)
        measure = CtdProfiles(1).measure;
        period = CtdProfiles(1).period;
        [x,y,z,~,Q] = getCtdGrid(gridLims,measure,period,fileDir);
        plotGrid(x,y,z,Q,CtdProfiles,gridLims,gridDepth,prefix,outDir);
    end

    % Temperature/Salinity Profiles
    plotProfiles(CtdProfiles,maxDepth,dataLims,prefix,outDir);
    
end

function hfig = plotGrid(x,y,z,Q,CtdProfiles,gridLims,gridDepth,prefix,outDir)

    % Variables
    nTransects = numel(CtdProfiles);
    [~,iDepth] = min(abs(z - gridDepth));
    measure = CtdProfiles(1).measure;
    period = CtdProfiles(1).period;
    
    % Grid Area
    [minLon,maxLon,minLat,maxLat] = boundaries([CtdProfiles.longitude],...
        [CtdProfiles.latitude]);
    distancePerDegree = 111.13; % km
    xwidth = distancePerDegree * below360(maxLon - minLon,'deg+') ...
        * cos(mean([CtdProfiles.latitude],'all')*pi/180);
    ywidth = (maxLat - minLat) * distancePerDegree;
    gridArea = xwidth * ywidth;
    
    % CTD Limits
    colorLims = [min([CtdProfiles.data],[],'all','omitnan'), ...
        max([CtdProfiles.data],[],'all','omitnan')];
    
    % Measure Units
    if strcmp(measure,'temperature')
        measureUnit = '°C';
    else % measure = 'salinity'
        measureUnit = 'ppt'; 
    end
    
    % Title Strings
    mainTitle = sprintf('\\bf\\fontsize{12}%s',strrep(prefix,'_','\_'));
    subTitle = sprintf('\\rm\\fontsize{10}%s, %0.0f km^2, %d transects',...
        upperFirst(period),gridArea,nTransects);
    
    % Create Figure
    hfig = figure;
    imagesc(x,y,Q(:,:,iDepth))
    set(gca,'YDir','normal')
    hold on
    for m = 1:nTransects
        plot(CtdProfiles(m).longitude,CtdProfiles(m).latitude,...
            'Color',[0.9 0.9 0.9],'Linewidth',1.5)
        plot(CtdProfiles(m).startPoint(2),CtdProfiles(m).startPoint(1),...
            'ro','MarkerSize',5,'MarkerFaceColor','r','MarkerEdgeColor','w',...
            'Color','none')
    end
    box on
    axis(gridLims)
    xlabel('\bfLongitude \rm[deg]')
    ylabel('\bfLatitude \rm[deg]')
    colormap(winter)
    caxis(colorLims)
    hcb = colorbar;
    hcb.Label.String = sprintf('\\bf\\fontsize{10}%s \\rm[%s]',...
        upperFirst(measure),measureUnit);
    hcb.Label.Rotation = -90;
    hcb.Label.Position(1) = hcb.Label.Position(1) + 1;
    pbaspect([1 1 1])
    set(gcf,'units','normalized','outerposition',[0 0.05 1 0.95])
     title({mainTitle;subTitle;''})
    fileName = sprintf('%s_%sGrid_%s_%0.0fkm2',strrep(prefix,' ',''),...
        upperFirst(measure),period,gridArea);
    filePath = fullfile(outDir,fileName);
    print(filePath,'-dpng','-r250')
    close(gcf)
end

function hfig = plotProfiles(CtdProfiles,maxDepth,dataLims,prefix,outDir)

    % Variables
    nTransects = numel(CtdProfiles);
    measure = CtdProfiles(1).measure;
    period = CtdProfiles(1).period;
    
    % Grid Area
    [minLon,maxLon,minLat,maxLat] = boundaries([CtdProfiles.longitude],...
        [CtdProfiles.latitude]);
    distancePerDegree = 111.13; % km
    xwidth = distancePerDegree * below360(maxLon - minLon,'deg+') ...
        * cos(mean([CtdProfiles.latitude],'all')*pi/180);
    ywidth = (maxLat - minLat) * distancePerDegree;
    gridArea = xwidth * ywidth;
    
    % Measure Units
    if strcmp(measure,'temperature')
        measureUnit = '°C';
    else % measure = 'salinity'
        measureUnit = 'ppt'; 
    end
    
    % Average Profile
    profilesData = [];
    for m = 1:nTransects % thin lines
        i1 = size(profilesData,1) + 1;
        i2 = i1 + size(CtdProfiles(m).data,1) - 1;
        profilesData(i1:i2,:) = CtdProfiles(m).data;
    end
    nProfiles = size(profilesData,1);
    profileMean = mean(profilesData,'omitnan');
    profileStd = std(profilesData,'omitnan');
    profileDepths = CtdProfiles(m).depth;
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

function [fileDir,outDir,gridLims,dataLims,gridDepth,maxDepth,prefix] = ...
    plotCtdProfiles_InputControl(CtdProfiles,varargin)

    % Initialise Default Parameters
    fileDir = '';
    outDir = fullfile(pwd,'CtdProfiles');
    gridLims = [];
    dataLims = [];
    gridDepth = [];
    maxDepth = [];
    prefix = '';

    % Retrieve Input Variables
    varargin = varargin{1};
    nVarargin = length(varargin);
    for m = 1:2:nVarargin
        inputProperty = lower(varargin{m}); % case insensitive
        inputProperties = lower({'FileDir','OutputDir','GridLimits',...
            'DataLimits','GridDepth','MaxDepth','Prefix'});
        if ~ismember(inputProperty,inputProperties)
            error('Invalid input property')
        else
            switch inputProperty
                case 'filedir'
                    fileDir = varargin{m+1};
                case 'outputdir'
                    outDir = varargin{m+1};
                case 'gridlimits'
                    gridLims = varargin{m+1};
                case 'datalimits'
                    dataLims = varargin{m+1};
                case 'griddepth'
                    gridDepth = varargin{m+1};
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
    
    % Error Control (variable input arguments)
    if ~isempty(fileDir) && ~isfolder(fileDir)
        error('FILEDIR is not a valid folder.')
    end
    if ~isempty(gridLims)
        if ~isnumeric(gridLims) || ~isvector(gridLims) || numel(gridLims) ~= 4
            error('GRIDLIMS must be a four-element numeric vector')
        end
        if gridLims(3) > gridLims(4)
           error(['Wrong GRIDLIMS definition: bottom latitude is larger '...
               'than top latitude'])
        end
        if any(gridLims([1 2]) < -180) || any(gridLims([1 2]) > 180)
            error(['Wrong GRIDLIMS: the longitude limits must be between '...
                '-180 and 180'])
        end
        if gridLims(3) < -90 || gridLims(4) > 90
            error(['Wrong GRIDLIMS: the latitude limits must be between '...
                '-90 and 90'])
        end
    end 
    if ~isempty(dataLims) && (~isnumeric(dataLims) ...
            || numel(size(dataLims)) ~= 2)
        dataLims = [];
        warning(['DATALIMS must be a two-element numeric vector. '...
            'DATALIMS will be fit to the extent of the data.'])
    end
    if ~isempty(gridDepth) && (~isscalar(gridDepth) ...
            || ~isnumeric(gridDepth) || gridDepth < 0)
        gridDepth = [];
        warning(['GRIDDEPTH must be a positive number. '...
            'GRIDDEPTH will be obtained automatically.'])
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
    
    % Set Grid Depth
    profileDepths = CtdProfiles(1).depth;
    if isempty(gridDepth)
        gridDepth = min(profileDepths);
    else
        [~,iDepth] = min(abs(gridDepth - profileDepths));
        gridDepth = depthsInLims(iDepth);
    end
    
    % Set Depth Limits
    if isempty(maxDepth)
        nTransects = length(CtdProfiles);
        for m = 1:nTransects
            iValid = any(~isnan(CtdProfiles(m).data));
            maxDepthInTransects(m) = max(CtdProfiles(m).depth(iValid));
        end
        maxDepth = max(maxDepthInTransects);
    end
    
    % Set Grid Limits
    if isempty(gridLims)
        [lonMin,lonMax,latMin,latMax] = boundaries(...
                [CtdProfiles.longitude],[CtdProfiles.latitude]);
        gridLims = [lonMin,lonMax,latMin,latMax];
    end
    
    % Set Data Limits
    if isempty(dataLims)  
        maxData = max([CtdProfiles.data],[],'all');
        minData = min([CtdProfiles.data],[],'all');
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

