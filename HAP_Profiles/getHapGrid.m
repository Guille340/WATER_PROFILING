function [x,y,z,t,Q] = getHapGrid(gridLims,measure,period,tempDir,saltDir,varargin)

    % Check Number of Input Arguments
    narginchk(5,11)
    nVarargin = nargin - 5;
    if rem(nVarargin,2)
        error('Property and value input arguments must come in pairs')
    end

    % Read temperature and salinity grids
    [x,y,z,t,Qt] = getCtdGrid(gridLims,'temperature',period,tempDir);
    [~,~,~,~,Qs] = getCtdGrid(gridLims,'salinity',period,saltDir);
    
    % Set values below seabed as NaN
    Qt(Qt > 1e2) = NaN;
    Qs(Qs > 1e2) = NaN;
    
    % Input and Error Control
    [speForm, denForm, absForm] = getHapGrid_InputControl(...
        gridLims,measure,period,tempDir,saltDir,varargin);
    
    % Constants
    HZ_TO_KHZ = 1e-3;
    ph = 8; % fixed acidity
    f0_khz = 10*2.^(1/3*(1:40))' * HZ_TO_KHZ; % frequency vector [kHz]
    latitude = mean(gridLims(3:4));
    
    % Compute Sound Speed, Density, and Absorption
    nx = length(x);
    ny = length(y);
    nz = length(z);
    Q = nan(ny,nx,nz);
    for m = 1:ny
        % Depth, Temperature, and Salinity (matrices)
        zr = repmat(z(:)', nx, 1);
        t = squeeze(Qt(m,:,:));
        s = squeeze(Qs(m,:,:));
        p = seawaterDepth2Pressure_LeroyParthiot1998(zr,latitude,0);
        f_khz = permute(repmat(f0_khz,[1, size(t)]),[2 3 1]);

        switch lower(measure)
            case 'soundspeed'
                c_ms = calculateSoundSpeed(t,s,p,zr,latitude,speForm);
                Q(m,:,:) = reshape(c_ms, [1, size(c_ms)]);

            case 'density'
                rho_kgm3 = calculateDensity(t,s,p,denForm);
                Q(m,:,:) = reshape(rho_kgm3, [1, size(rho_kgm3)]);

            case 'absorption'
                c_ms = calculateSoundSpeed(t,s,p,zr,latitude,speForm);
                alpha = calculateAbsorption(t,s,ph,zr,f_khz,c_ms,absForm);
                Q(m,:,:) = reshape(alpha, [1, size(alpha)]);
        end
    
    end

end

function c_ms = calculateSoundSpeed(t,s,p,z,latitude,speForm)

    switch speForm
        case 'ChenMillero1977'
            c_ms = seawaterSoundSpeed_ChenMillero1977(t,s,p);
    
        case 'Coppens1980'
            c_ms = seawaterSoundSpeed_Coppens1980(t,s,z,latitude);
            
        case 'DelGrosso1974'
            c_ms = seawaterSoundSpeed_DelGrosso1974(t,s,p);
            
        case 'FryePugh1971'
            c_ms = seawaterSoundSpeed_FryePugh1971(t,s,p);
            
        case 'Kinsler1962'
            c_ms = seawaterSoundSpeed_Kinsler1962(t,s,z);
            
        case 'Kinsler2000'
            c_ms = seawaterSoundSpeed_Kinsler2000(t,s,p);
            
        case 'Leroy1969'
            c_ms = seawaterSoundSpeed_Leroy1969(t,s,z,latitude);
            
        case 'Leroy2008'
            c_ms = seawaterSoundSpeed_Leroy2008(t,s,z,latitude);
            
        case 'Lovett1978'
            c_ms = seawaterSoundSpeed_Lovett1978(t,s,p);
            
        case 'Mackenzie1981'
            c_ms = seawaterSoundSpeed_Mackenzie1981(t,s,z);
            
        case 'Medwin1975'
            c_ms = seawaterSoundSpeed_Medwin1975(t,s,z);
            
        case 'Ross1978'
            c_ms = seawaterSoundSpeed_Ross1978(t,s,p);
            
        case 'Wilson1960'
            c_ms = seawaterSoundSpeed_Wilson1960(t,s,p);
    end

end

function rho_kgm3 = calculateDensity(t,s,p,denForm)

    switch denForm
        case 'FofonoffMillard1983'
            rho_kgm3 = seawaterDensity_FofonoffMillard1983(t,s,p);   
    end

end

function alpha = calculateAbsorption(t,s,ph,z,f_khz,c_ms,absForm)

    % Constants
    HZ_TO_KHZ = 1e-3;
    MS_TO_KMS = 1e-3;

    % Process
    nFreq = size(f_khz,3);
    alpha_dbkm = zeros([size(t), nFreq]);
    switch absForm
        case 'AinslieMcColm1998'
            alpha_dbkm = seawaterAbsorption_AinslieMcColm1998(...
                t,s,ph,z,f_khz,'tot');
            
        case 'FisherSimmons1977'
            alpha_dbkm = seawaterAbsorption_FisherSimmons1977(...
                t,z,f_khz,'tot');
            
        case 'FrancoisGarrison1982'
            alpha_dbkm = seawaterAbsorption_FrancoisGarrison1982(...
                t,s,ph,z,f_khz,'tot');
            
        case 'Kinsler2000'
            alpha_dbkm = seawaterAbsorption_Kinsler2000(t,s,ph,z,f_khz,'tot');
    end 
    alpha_dblam = alpha_dbkm .* c_ms ./ f_khz * MS_TO_KMS * HZ_TO_KHZ; % dB/wavelength for each f
    alpha = mean(alpha_dblam,3) + std(alpha_dblam,[],3); % mean over f

end


function [speForm,denForm,absForm] = getHapGrid_InputControl(...
    gridLims,measure,period,tempDir,saltDir,varargin)

    % Initialise Default Parameters
    speForm = 'Mackenzie1981';
    denForm = 'FofonoffMillard1983';
    absForm = 'AinslieMcColm1998';

    % Retrieve Input Variables
    varargin = varargin{1};
    nVarargin = length(varargin);
    for m = 1:2:nVarargin
        inputProperty = lower(varargin{m}); % case insensitive
        inputProperties = lower({'SoundSpeedFormula','DensityFormula',...
            'AbsorptionFormula'});
        if ~ismember(inputProperty,inputProperties)
            error('Invalid input property')
        else
            switch inputProperty
                case 'soundspeedformula'
                    speForm = varargin{m+1};
                case 'densityformula'
                    denForm = varargin{m+1};
                case 'absorptionformula'
                    absForm = varargin{m+1};
            end
        end
    end
    
    % Error Control (general)
    if ~isnumeric(gridLims) || ~isvector(gridLims) || numel(gridLims) ~= 4
        error('GRIDLIMS must be a four-element numeric vector')
    end
    if gridLims(3) > gridLims(4)
       error('Wrong GRIDLIMS: bottom latitude is larger than top latitude')
    end
    if any(gridLims([1 2]) < -180) || any(gridLims([1 2]) > 180)
        error('Wrong GRIDLIMS: the longitude limits must be between -180 and 180')
    end
    if gridLims(3) < -90 || gridLims(4) > 90
        error('Wrong GRIDLIMS: the latitude limits must be between -90 and 90')
    end
    measure_valid = {'soundspeed','density','absorption'};
    if ~ischar(measure) || ~any(strcmp(measure,measure_valid))
        error(['MEASURE is not a valid character string. Valid options ' ...
            'are: ''soundspeed'', ''density'', ''absorption'').'])
    end
    validPeriods = {'year','january','february','march','april','may',...
        'june','july','august','september','october','november',...
        'december','winter','spring','summer','fall'};
    if ~ischar(period) || ~any(strcmp(period,validPeriods))
        error('PERIOD is not a valid string')
    end
    if ~isfolder(tempDir)
        error('TEMPDIR is not a valid directory')
    end
    if ~isfolder(saltDir)
        error('SALTDIR is not a valid directory')
    end
    
    % Error control (variable input arguments)
    speForm_valid = {'ChenMillero1977','Coppens1980','DelGrosso1974',...
        'FryePugh1971','Kinsler1962','Kinsler2000','Leroy1969',...
        'Leroy2008','Lovett1978','Mackenzie1981','Medwin1975',...
        'Ross1978','Wilson1960'};
    if ~ischar(speForm) || ~ismember(lower(speForm),lower(speForm_valid))
        error('SOUNDSPEEDFORMULA is not a valid character string')
    end   
    denForm_valid = {'FofonoffMillard1983'};
    if ~ischar(denForm) || ~ismember(lower(denForm),lower(denForm_valid))
        error('DENSITYFORMULA is not a valid character string')
    end
    absForm_valid = {'AinslieMcColm1998','FisherSimmons1977',...
        'FrancoisGarrison1982','Kinsler2000'};
    if ~ischar(absForm) || ~ismember(lower(absForm),lower(absForm_valid))
        error('ABSORPTIONFORMULA is not a valid character string')
    end
    
end

