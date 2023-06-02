%  isTrue = isCtdProfile(S)
%
%  DESCRIPTION
%  Returns TRUE if the input structure S is a multi-element CTD profile 
%  structure returned by GETCTDPROFILES. For details about the fields in
%  a CTDPROFILE structure, see INITIALISECTDPROFILE.
%
%  INPUT VARIABLES
%  - S: input structure
%
%  OUTPUT VARIABLES
%  - isTrue: TRUE if S is a multi-element structure CTDPROFILE.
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
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function isTrue = isCtdProfile(S)

isTrue = false;

% Verify Field Names in Layer 1
ProfileFields_valid = fieldnames(initialiseCtdProfile);
ProfileFields = fieldnames(S);
flag_layer1 = all(ismember(ProfileFields_valid,ProfileFields)) ...
    && all(ismember(ProfileFields,ProfileFields_valid));

% Output
if flag_layer1
    isTrue = true;    
end
