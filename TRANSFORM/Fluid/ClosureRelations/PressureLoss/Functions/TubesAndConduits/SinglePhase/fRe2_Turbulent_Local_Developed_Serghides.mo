within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
function fRe2_Turbulent_Local_Developed_Serghides "f*Re^2 | Turbulent | Local | Fully developed | Serghides"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.Length dimension "Hydraulic diameter";
  input SI.Length roughness "Average height of surface asperities";
  output SItf.NonDim fRe2 "Friction factor*Re^2";
protected
  SItf.NonDim delta = roughness/dimension;
  SI.ReynoldsNumber Re_int = max(Re,20) "Above 12, below which A is negative";
  Real A, B, C;
algorithm
  A := -2*Modelica.Math.log10(delta/3.7 + 12/Re_int);
  B := -2*Modelica.Math.log10(delta/3.7 + 2.51*A/Re_int);
  C := -2*Modelica.Math.log10(delta/3.7 + 2.51*B/Re_int);
  fRe2 :=(Re_int/(A - (B - A)^2/(C - 2*B + A)))^2;
end fRe2_Turbulent_Local_Developed_Serghides;
