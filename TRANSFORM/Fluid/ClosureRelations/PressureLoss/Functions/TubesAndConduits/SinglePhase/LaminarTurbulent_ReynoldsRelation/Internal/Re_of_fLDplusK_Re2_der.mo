within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation.Internal;
function Re_of_fLDplusK_Re2_der
  "Time derivative of Re_of_fLDplusK_Re2 for constant A, B and C"
  extends Modelica.Icons.Function;
  input Real fLDplusK_Re2 "Modified loss coefficient (fL/D+K)*Re^2";
  input Real A "Constant part of the loss coefficient";
  input Real B "Factor of the Reynolds number dependent part of the loss coefficient";
  input Real C "Exponent of the Reynolds number in the loss coefficient";
  input Real dfLDplusK_Re2 "Derivative of fLDplusK_Re2";
  output Real dRe "Derivative of the Reynolds number";
protected
  SI.ReynoldsNumber Re=Re_of_fLDplusK_Re2(fLDplusK_Re2, A, B, C) "Reynolds number";
algorithm
  if Re > 0 then
    dRe := dfLDplusK_Re2/(2*A*Re + (2 - C)*B*Re^(1 - C));
  elseif C == 1 and B > 0 then
    // Linear law at zero flow
    dRe := dfLDplusK_Re2/B;
  elseif C > 1 and B > 0 then
    dRe := 0;
  else
    // Infinite slope at zero flow (C < 1, or B = 0)
    dRe := dfLDplusK_Re2*Modelica.Constants.inf;
  end if;
  annotation (smoothOrder=1, Documentation(info="<html>
<p>Derivative of <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation.Internal.Re_of_fLDplusK_Re2\">Re_of_fLDplusK_Re2</a> with respect to its first input, times dfLDplusK_Re2:</p>
<p>dRe = dfLDplusK_Re2 / (2&middot;A&middot;Re + (2-C)&middot;B&middot;Re<sup>1-C</sup>)</p>
<p>At zero Reynolds number the slope is 1/B for C = 1, zero for 1 &lt; C &lt; 2, and infinite for C &lt; 1 or B = 0; the function returns <code>Modelica.Constants.inf</code> times dfLDplusK_Re2 there.</p>
</html>"));
end Re_of_fLDplusK_Re2_der;
