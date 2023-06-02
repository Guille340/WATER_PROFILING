%  isTrue = isWaterProfile(S)
%
%  DESCRIPTION
%  Returns TRUE if the input structure S is a multi-element water profile 
%  structure returned by GETWATERPROFILES. For details about the fields in
%  a WATERPROFILE structure, see INITIALISEWATERPROFILE.
%
%  INPUT VARIABLES
%  - S: input structure
%
%  OUTPUT VARIABLES
%  - isTrue: TRUE if S is a multi-element structure WATERPROFILE.
%     
%  FUNCTION DEPENDENCIES
%  - initialiseWaterProfile
%
%  LIBRARY DEPENDENCIES
%  - CTD_Profiles
%  
%  FUNCTION CALLS
%  1. isTrue = isWaterProfile(S)
%
%  See also initialiseWaterProfile
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function isTrue = isWaterProfile(S)

isTrue = false;

% Verify Field Names in Layer 1
ProfileFields_valid = fieldnames(initialiseWaterProfile);
ProfileFields = fieldnames(S);
flag_layer1 = all(ismember(ProfileFields_valid,ProfileFields)) ...
    && all(ismember(ProfileFields,ProfileFields_valid));

% Output
if flag_layer1
    isTrue = true;    
end
