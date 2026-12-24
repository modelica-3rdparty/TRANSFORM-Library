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
  annotation (Documentation(info="<html>
<p>Friction factor times the square of the Reynolds number for developed turbulent flow in smooth and rough pipes, from the explicit equation of Serghides [Serghides1984] for the Colebrook-White friction factor. It is closer to Colebrook-White than <code>fRe2_Turbulent_Local_Developed_SwameeJain</code>, at the cost of more logarithms. The pressure loss of a pipe is <code>fRe2*length*mu^2/(2*rho*D^3)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Within 0.01 % of the Colebrook-White equation for Reynolds numbers above 4000 and a relative roughness of up to 0.05.</li>
<li>For turbulent flow only. Below a Reynolds number of 20 the value for 20 is returned, so it does not go to zero with the flow: join it with a laminar value, as <code>fRe2_SinglePhase_2Region</code> does.</li>
</ul>
<h4>References</h4>
<p>[Serghides1984] Serghides, T. K. <i>Estimate friction factor accurately</i>. Chemical Engineering 91(5), 63-64, 1984.</p>
</html>"));
end fRe2_Turbulent_Local_Developed_Serghides;
