%  isTrue = isCtdProfile(S)
%
%  DESCRIPTION
%  Returns TRUE if the input structure S is a CTD profile structure 
%  returned by GETCTDPROFILES. For details about the fields in a 
%  CTDPROFILE structure, see INITIALISECTDPROFILE.
%
%  The function works with a single- or multi-element input structure S.
%
%  INPUT VARIABLES
%  - S: input structure
%
%  OUTPUT VARIABLES
%  - isTrue: TRUE if S is a CTDPROFILE structure.
%     
%  FUNCTION DEPENDENCIES
%  - initialiseCtdProfile
%
%  LIBRARY DEPENDENCIES
%  - CTD_Profiles
%  
%  FUNCTION CALLS
%  1. isTrue = isCtdProfile(S)
%
%  See also initialiseCtdProfile

%  VERSION 2.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  27 Nov 2025
%  - Included checks for levels 2 and 3 (Slices and Layers fields)
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function isTrue = isCtdProfile(S)

isTrue = false;

S_valid = initialiseCtdProfile();

% Verify Field Names in Layer 1
layer1Fields_valid = fieldnames(S_valid);
layer1Fields = fieldnames(S);
flag_layer1 = all(ismember(layer1Fields_valid,layer1Fields)) ...
    && all(ismember(layer1Fields,layer1Fields_valid));

if flag_layer1
    layer2Fields_valid = fieldnames(S_valid.Slices);
    layer2Fields = fieldnames(S(1).Slices);
    flag_layer2 = all(ismember(layer2Fields_valid,layer2Fields)) ...
        && all(ismember(layer2Fields,layer2Fields_valid));

    if flag_layer2
        layer3Fields_valid = fieldnames(S_valid.Slices.Layers);
        layer3Fields = fieldnames(S(1).Slices(1).Layers);
        flag_layer3 = all(ismember(layer3Fields_valid,layer3Fields)) ...
            && all(ismember(layer3Fields,layer3Fields_valid));
    end

end

% Output
if flag_layer1 && flag_layer2 && flag_layer3
    isTrue = true;    
end
