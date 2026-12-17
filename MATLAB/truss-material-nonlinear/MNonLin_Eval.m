%% Define Stress-Strain Relationship (Parameters Of Nonlinearity Of Material)
function [Sigma,ET]=MNonLin_Eval(Epsilon)
if abs(Epsilon)<=.00075
    Sigma=Epsilon*200e9;
    ET=200e9;% Derivation of Sigma with respect to Epsilon

elseif Epsilon>.00075
    Sigma=(Epsilon-.00075)*9.5238e9+150e6;
    ET=9.5238e9;% Derivation of Sigma with respect to Epsilon
elseif Epsilon<.00075
    Sigma=(Epsilon+.00075)*9.5238e9-150e6;
    ET=9.5238e9;% Derivation of Sigma with respect to Epsilon   
end    