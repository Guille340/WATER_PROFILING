function plotHapGrid(HapProfiles,measure,tempDir,saltDir,varargin)

    % Check Number of Input Arguments
    narginchk(4,14)
    nVarargin = nargin - 4;
    if rem(nVarargin,2)
        error('Property and value input arguments must come in pairs')
    end
    
    % Input and Error Control
    [outDir,gridLims,gridDepth,prefix,transects] = ...
        plotHapGrid_InputControl(HapProfiles,measure,tempDir,saltDir,varargin);
    
    % 2D Temperature/Salinity & Transects
    [x,y,z,~,Q] = getHapGrid(gridLims,measure,HapProfiles(1).period,tempDir,saltDir);
    plotGrid(x,y,z,Q,HapProfiles,measure,outDir,gridLims,gridDepth,prefix,transects);
    
end

function hfig = plotGrid(x,y,z,Q,HapProfiles,measure,outDir,gridLims,gridDepth,prefix,transects)

    % Variables
    cnt = 0;
    flag = true;
    while flag
        cnt = cnt + 1;
        flag = ~all(isnan(squeeze(Q(:,:,cnt))), 'all');
    end
    iDepthMax = cnt - 1; % index of max depth with at least one non-nan value
    [~,iDepth] = min(abs(z(1:iDepthMax) - gridDepth));
    period = HapProfiles(1).period;

    % Points in (lat,lon)
    nTransects = length(HapProfiles);
    nRanges = length(HapProfiles(1).Slices); % ranges are the same for all transects
    latitudes = nan(nTransects,nRanges);
    longitudes = nan(nTransects,nRanges);
    for m = 1:nTransects
        r = [HapProfiles(m).Slices.range];
        [latitudes(m,:),longitudes(m,:)] = vincentyDirect(HapProfiles(m).latitude,...
            HapProfiles(m).longitude, HapProfiles(m).bearing, r, 'Warning', false);
    end
    
    % Grid Area
    DISTANCE_PER_DEGREE = 111.13; % km
    xwidth =  DISTANCE_PER_DEGREE * below360(gridLims(2) - gridLims(1),'deg+') ...
        * cos(0.5*(gridLims(3) + gridLims(4))*pi/180);
    ywidth = (gridLims(4) - gridLims(3)) * DISTANCE_PER_DEGREE;
    gridArea = xwidth * ywidth;

    % Measure Units
    measure = lower(measure);
    if strcmp(measure,'soundspeed')
        measureUnit = 'm/s';
    elseif strcmp(measure,'density')
        measureUnit = 'kg/m^3';
    else % measure = 'absorption'
        measureUnit = 'dB/\lambda';
    end
    
    % Create Figure
    hfig = figure;
    himg = imagesc(x,y,Q(:,:,iDepth));
    set(gca,'YDir','normal')

    % Plot transects
    if transects
        hold on
        for m = 1:nTransects
            plot(longitudes(m,:),latitudes(m,:),'Color',[0.9 0.9 0.9],'Linewidth',1.5)
            plot(HapProfiles(m).longitude,HapProfiles(m).latitude,...
                'ro','MarkerSize',5,'MarkerFaceColor','r','MarkerEdgeColor','w',...
                'Color','none')
        end
    end

    % Figure dimensions
    axis(gridLims)
    pbaspect([1 1 1])
    set(gca,'FontSize',13)
    set(gcf,'units','normalized','outerposition',[0 0.05 1 0.95])
    box on

    % Title
    mainTitle = sprintf('\\bf\\fontsize{14}%s',strrep(prefix,'_','\_'));
    subTitle = sprintf('\\rm\\fontsize{12}%s, Grid Area %0.0f km^2, Depth %0.0f m',...
        upperFirst(period),gridArea,z(iDepth));
    title({mainTitle;subTitle;''})

    % Labels
    xlabel('Longitude \rm[deg]')
    ylabel('Latitude \rm[deg]')

    % Make NaNs transparent
    set(gca, 'Color', [1 1 1]); % background white
    alphaData = ~isnan(Q(:,:,iDepth)); % 1 for non-NaN, 0 for NaN
    set(himg,'AlphaData', alphaData);

    % Colorbar
    cmap = winter(512);
    colormap(cmap(257:512,:))
    colorLims = [min([squeeze(Q(:,:,iDepth))],[],'all','omitnan'), ...
        max([squeeze(Q(:,:,iDepth))],[],'all','omitnan')];
    clim([colorLims(1), colorLims(2)+eps])
    hcb = colorbar;
    hcb_str = upperFirst(measure);
    if strcmpi(measure, 'soundspeed'), hcb_str = 'Sound Speed'; end
    hcb.Label.String = sprintf('\\fontsize{11}%s \\rm[%s]',...
        hcb_str,measureUnit);
    hcb.Label.Rotation = -90;
    hcb.Label.Position(1) = hcb.Label.Position(1) + 1;
    hcb.FontSize = 11;

    % Save figure
    fileName = sprintf('%s_%sGrid_%s_%0.0fkm2',strrep(prefix,' ',''),...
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

function [outDir,gridLims,gridDepth,prefix,transects] = ...
    plotHapGrid_InputControl(HapProfiles,measure,tempDir,saltDir,varargin)

    % Initialise Default Parameters
    outDir = fullfile(pwd,'HapProfiles');
    gridLims = [];
    gridDepth = [];
    prefix = '';
    transects = false;

    % Retrieve Input Variables
    varargin = varargin{1};
    nVarargin = length(varargin);
    for m = 1:2:nVarargin
        inputProperty = lower(varargin{m}); % case insensitive
        inputProperties = lower({'OutputDir','GridLimits',...
            'GridDepth','Prefix','Transects'});
        if ~ismember(inputProperty,inputProperties)
            error('Invalid input property')
        else
            switch inputProperty
                case 'outputdir'
                    outDir = varargin{m+1};
                case 'gridlimits'
                    gridLims = varargin{m+1};
                case 'griddepth'
                    gridDepth = varargin{m+1};
                case 'prefix'
                    prefix = varargin{m+1};
                case 'transects'
                    transects = varargin{m+1};
            end
        end
    end

    % Error Control (general)
    if ~isHapProfile(HapProfiles(1))
        error('HAPPROFILES is not a valid hydroacoustic parameter (HAP) profiles structure')
    end
    measure_valid = {'soundspeed','density','absorption'};
    if ~ischar(measure) || ~any(strcmp(measure,measure_valid))
        error(['MEASURE is not a valid character string. Valid options ' ...
            'are: ''soundspeed'', ''density'', ''absorption'').'])
    end
    if ~ischar(tempDir) || ~isfolder(tempDir)
        error('TEMPDIR is not a valid directory')
    end
     if ~ischar(saltDir) || ~isfolder(saltDir)
        error('SALTDIR is not a valid directory')
    end
    
    % Error Control (variable input arguments)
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
    if ~isempty(gridDepth) && (~isscalar(gridDepth) ...
            || ~isnumeric(gridDepth) || gridDepth < 0)
        gridDepth = [];
        warning(['GRIDDEPTH must be a positive number. '...
            'GRIDDEPTH will be obtained automatically.'])
    end
    if ~ischar(prefix)
        prefix = '';
        warning(['PREFIX must be a character string. No prefix will be '...
            'used (PREFIX = '''')'])
    end
    if ~isscalar(transects) || ~ismember(transects, [0,1,true,false])
        transects = false;
        warning(['TRANSECTS must be a logical scalar, 0, or 1. ' ...
            'Transects will not be plotted (TRANSECTS = false).'])
    end
    
    % Set Grid Depth
    profileDepths = [];
    nTransects = length(HapProfiles);
    for m = 1:nTransects
        nRanges = length(HapProfiles(m).Slices);
        for n = 1:nRanges
            profileDepths = unique([HapProfiles(m).Slices(n).Layers(1).depth; profileDepths]);
        end
    end
    if isempty(gridDepth)
        gridDepth = min(profileDepths);
    else
        [~,iDepth] = min(abs(gridDepth - profileDepths));
        gridDepth = profileDepths(iDepth);
    end
    
    % Set Grid Limits
    if isempty(gridLims)
        % Points in (lat,lon)
        nTransects = length(HapProfiles);
        nRanges = length(HapProfiles(1).Slices); % same ranges for all transects
        latitudes = nan(nTransects,nRanges);
        longitudes = nan(nTransects,nRanges);
        for m = 1:nTransects
            r = [HapProfiles(m).Slices.range];
            [latitudes(m,:),longitudes(m,:)] = vincentyDirect(HapProfiles(m).latitude,...
            HapProfiles(m).longitude, HapProfiles(m).bearing, r, 'Warning', false);
        end

        % Calculate grid limits
        [lonMin,lonMax,latMin,latMax] = boundaries(longitudes,latitudes);
        gridLims = [lonMin,lonMax,latMin,latMax];
    end
    
    % Set Output Directory
    if ~isfolder(outDir)
        mkdir(outDir)
    end
end

