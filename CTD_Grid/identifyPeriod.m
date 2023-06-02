%  [periodGroup,periodId] = identifyPeriod(period)
%
%  DESCRIPTION
%  Given a character string representing a specific time PERIOD ('year',
%  'january' to 'december', or 'winter' to 'fall'), the function returns
%  the category PERIODGROUP of that period ('annual', 'seasonal', 'monthly')
%  the a numeric identifier PERIODID for that period (0 for 'year', 1-12 
%  for 'january' to 'february', and 13-16 for 'winter' to 'fall').
%
%  The PERIOD, PERIODGROUP and PERIODID are consistent with the naming
%  convention used in the NetCDF files of the World Ocean Atlas.
%
%  INPUT VARIABLES
%  - period: character string representing an annual, seasonal or monthly
%    time period. The options are: 'year', 'january', 'february', 'march',
%    'april', 'may', 'june', 'july', 'august', 'september', 'october',
%    'november', 'december', 'winter', 'spring', 'summer', and 'fall'.
%
%  OUTPUT VARIABLES
%  - periodGroup: category for the input period.
%    # 'annual': for PERIOD = 'year'
%    # 'seasonal': for PERIOD = 'winter' to 'fall'
%    # 'monthly': for PERIOD = 'january' to 'december'
%  - periodId: number representing the period.
%    # 0: for PERIOD = 'year'
%    # 1-12: for PERIOD = 'january' to 'december'
%    # 13-16: for PERIOD = 'winter' to 'fall'
%
%  INTERNALLY CALLED FUNCTIONS
%  - None
%
%  FUNCTION CALLS
%  1. [periodGroup,periodId] = identifyPeriod(period)
   
%  VERSION 1.0
%  Guillermo Jimenez Arranz
%  email: gjarranz@gmail.com
%  13 Apr 2023

function [periodGroup,periodId] = identifyPeriod(period)

switch period
    case 'year'
        periodId = 0;
        periodGroup = 'annual';
    case 'january'
        periodId = 1;
        periodGroup = 'monthly';
    case 'february'
        periodId = 2;
        periodGroup = 'monthly';
    case 'march'
        periodId = 3;
        periodGroup = 'monthly';
    case 'april'
        periodId = 4;
        periodGroup = 'monthly';
    case 'may'
        periodId = 5;
        periodGroup = 'monthly';
    case 'june'
        periodId = 6;
        periodGroup = 'monthly';
    case 'july'
        periodId = 7;
        periodGroup = 'monthly';
    case 'august'
        periodId = 8;
        periodGroup = 'monthly';
    case 'september'
        periodId = 9;
        periodGroup = 'monthly';
    case 'october'
        periodId = 10;
        periodGroup = 'monthly';
    case 'november'
        periodId = 11;
        periodGroup = 'monthly';
    case 'december'
        periodId = 12;
        periodGroup = 'monthly';
    case 'winter'
        periodId = 13;
        periodGroup = 'seasonal';
    case 'spring'
        periodId = 14;
        periodGroup = 'seasonal';
    case 'summer'
        periodId = 15;
        periodGroup = 'seasonal';
    case 'fall'
        periodId = 16;
        periodGroup = 'seasonal';
end