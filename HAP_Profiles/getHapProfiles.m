function HapProfiles = getHapProfiles(CtdProfiles, varargin)
    % Check Number of Input Arguments
    narginchk(1,7)
    nVarargin = nargin - 1;
    if rem(nVarargin,2)
        error('Property and value input arguments must come in pairs')
    end
    
    % Input and Error Control
    [speForm,denForm,absForm] = getHapProfiles_InputControl(...
        CtdProfiles,varargin);
    
    % Variables
    HZ_TO_KHZ = 1e-3;
    MS_TO_KMS = 1e-3;
    ph = 8; % fixed acidity
    f0_khz = 10*2.^(1/3*(1:40))' * HZ_TO_KHZ; % frequency vector [kHz]
    nFreq = length(f0_khz);
    latitude = mean([CtdProfiles.latitude],'all');
    
    % Compute Sound Speed, Density, and Absorption
    HapProfiles = initialiseHapProfile();
    nTransects = length(CtdProfiles);
    for m = 1:nTransects       
        nRanges = length(CtdProfiles(m).Slices);
        for n = 1:nRanges
            % Depth, Temperature, and Salinity (matrices)
            z = CtdProfiles(m).Slices(n).Layers(1).depth;
            t = CtdProfiles(m).Slices(n).Layers(1).temperature;
            s = CtdProfiles(m).Slices(n).Layers(1).salinity;

            p = seawaterDepth2Pressure_LeroyParthiot1998(z,latitude,0);
            f_khz = permute(repmat(f0_khz,[1, size(t)]),[2 3 1]);
            
            % Sound Speed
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
            
            % Density
            switch denForm
                case 'FofonoffMillard1983'
                    rho_kgm3 = seawaterDensity_FofonoffMillard1983(t,s,p);   
            end
            
            % Absorption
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
            
            % Populate Profiles Structure
            HapProfiles(m).latitude = CtdProfiles(m).latitude;
            HapProfiles(m).longitude = CtdProfiles(m).longitude;
            HapProfiles(m).period = CtdProfiles(m).period;
            HapProfiles(m).bearing = CtdProfiles(m).bearing;
            HapProfiles(m).Slices(n,1).range = CtdProfiles(m).Slices(n).range;
            HapProfiles(m).Slices(n,1).Layers(1).name = CtdProfiles(m).Slices(n).Layers(1).name;
            HapProfiles(m).Slices(n,1).Layers(1).isHalfSpace = CtdProfiles(m).Slices(n).Layers(1).isHalfSpace;
            HapProfiles(m).Slices(n,1).Layers(1).depth = CtdProfiles(m).Slices(n).Layers(1).depth;
            HapProfiles(m).Slices(n,1).Layers(1).soundspeed = c_ms(:);
            HapProfiles(m).Slices(n,1).Layers(1).density = rho_kgm3(:);
            HapProfiles(m).Slices(n,1).Layers(1).absorption = alpha(:);
        end
    end
end

function [speForm,denForm,absForm] = getHapProfiles_InputControl(...
    CtdProfiles, varargin)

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
    
    % Error control (general)
    if ~isCtdProfile(CtdProfiles)
        error('CTDPROFILES is not a valid CTD profile structure')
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
