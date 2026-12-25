within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
function fRe2_Turbulent_Local_Developed_SwameeJain "f*Re^2 | Turbulent | Local | Fully developed | Swamee-Jain"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.Length dimension "Hydraulic diameter";
  input SI.Length roughness "Average height of surface asperities";
  output SItf.NonDim fRe2 "Friction factor*Re^2";
protected
  SItf.NonDim delta = roughness/dimension;
  SI.ReynoldsNumber Re_int = max(Re,10);
algorithm
  fRe2 :=0.25*(Re_int/(Modelica.Math.log10(delta/3.7 + 5.74/Re_int^0.9)))^2;
  annotation (Documentation(info="<html>
<p>Friction factor times the square of the Reynolds number for developed turbulent flow in smooth and rough pipes [Swamee1976]. The pressure loss of a pipe is <code>fRe2*length*mu^2/(2*rho*D^3)</code>.</p>
<h4>Equations</h4>
<p><code>fRe2 = 0.25*(Re/log10(roughness/(3.7*D) + 5.74/Re^0.9))^2</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>Within about 3 % of the Colebrook-White equation for Reynolds numbers above 4000 and a relative roughness of up to 0.05.</li>
<li>For turbulent flow only. Below a Reynolds number of 10 the value for 10 is returned, so it does not go to zero with the flow: join it with a laminar value, as <code>fRe2_SinglePhase_2Region</code> does.</li>
</ul>
<h4>References</h4>
<p>[Swamee1976] Swamee, P. K. and Jain, A. K. <i>Explicit equations for pipe-flow problems</i>. Journal of the Hydraulics Division, ASCE 102(5), 657-664, 1976.</p>
</html>"));
end fRe2_Turbulent_Local_Developed_SwameeJain;
