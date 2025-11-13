%  isTrue = isHapProfile(S)
%
%  DESCRIPTION
%  Returns TRUE if the input structure S is a multi-element water profile 
%  structure returned by GETHAPPROFILES. For details about the fields in
%  a HAPPROFILE structure, see INITIALISEHAPPROFILE.
%
%  INPUT VARIABLES
%  - S: input structure
%
%  OUTPUT VARIABLES
%  - isTrue: TRUE if S is a multi-element structure HAPPROFILE.
%     
%  FUNCTION DEPENDENCIES
%  - initialiseHapProfile
%
%  LIBRARY DEPENDENCIES
%  - CTD_Profiles
%  
%  FUNCTION CALLS
%  1. isTrue = isHapProfile(S)
%
%  See also initialiseHapProfile
   
%  VERSION 1.1
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  11 Nov 2025
%
%  - Changed initialiseWaterProfile to initialiseHapProfile.
%  - Updated help.
%
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function isTrue = isHapProfile(S)

isTrue = false;

% Verify Field Names in Layer 1
ProfileFields_valid = fieldnames(initialiseHapProfile);
ProfileFields = fieldnames(S);
flag_layer1 = all(ismember(ProfileFields_valid,ProfileFields)) ...
    && all(ismember(ProfileFields,ProfileFields_valid));

% Output
if flag_layer1
    isTrue = true;    
end
