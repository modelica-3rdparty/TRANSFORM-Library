within TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions;
function x_SubcooledBoiling
  "Quality with the vapor that forms at a hot wall before the liquid as a whole boils (Saha and Zuber, Levy)"
  extends Modelica.Icons.Function;
  input SItf.NonDim x_th "Thermodynamic quality, below 0 in subcooled liquid";
  input SI.HeatFlux q "Heat flux at the heated wall, positive into the fluid";
  input SItf.MassFlux G "Mass flux";
  input SI.Length D_hyd "Hydraulic diameter";
  input SI.ThermalConductivity lambda_lsat "Saturated liquid thermal conductivity";
  input SI.SpecificHeatCapacity cp_lsat "Saturated liquid specific heat capacity";
  input SI.SpecificEnthalpy h_lv "Heat of evaporation";
  output SI.QualityFactor x_abs "Mass quality with this vapor";
protected
  SItf.NonDim x_onset "Thermodynamic quality at which bubbles begin to leave the wall";
  Real f "Part of the onset quality that is left at x_th";
algorithm
  // The smaller one of the two limits holds; they meet at a Peclet number of 7e4
  x_onset := -max(1e-6, max(0, q)*min(0.0022*D_hyd*cp_lsat/lambda_lsat, 153.8/max(1e-6, abs(G)))/h_lv);
  if x_th <= x_onset then
    x_abs := 0;
  else
    f := x_onset*exp(x_th/x_onset - 1);
    x_abs := min(1, (x_th - f)/(1 - f));
  end if;
  annotation (Documentation(info="<html>
<p>Mass quality of a heated flow with the vapor that forms at the wall while the liquid as a whole is still below boiling: the onset of Saha and Zuber [Saha1974] and the exponential profile of Levy [Levy1967] in their form. In equilibrium there is no vapor there.</p>
<h4>Equations</h4>
<pre>x_onset = -q/h_lv*min(0.0022*D_hyd*cp_lsat/lambda_lsat, 153.8/G)
x_abs = (x_th - f)/(1 - f),  f = x_onset*exp(x_th/x_onset - 1)    for x_th above x_onset, else 0</pre>
<p>Well above boiling <code>x_abs</code> approaches <code>x_th</code>. Without heating it is <code>x_th</code>, at least 0.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For steady flow along a heated wall. Vapor that is carried into colder liquid or an unheated part does not condense.</li>
<li>The onset is an average of measurements with large scatter, for 0.1 to 13.8 MPa and diameters of 4 to 13 mm.</li>
<li>The vapor does not act on the pressure loss, the density or the heat transfer of a pipe model.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Give the result to <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions.alphaV_DriftFlux\">alphaV_DriftFlux</a> for the void fraction. With equal velocities it comes out too high.</li>
</ul>
<h4>References</h4>
<p>[Saha1974] P. Saha, N. Zuber. Point of net vapor generation and vapor void fraction in subcooled boiling. <i>Proc. 5th Int. Heat Transfer Conf.</i>, Tokyo, vol. 4, 175-179, 1974.<br>
[Levy1967] S. Levy. Forced convection subcooled boiling: prediction of vapor volumetric fraction. <i>Int. J. Heat Mass Transfer</i> 10, 951-965, 1967.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/VoidFraction/Functions/x_SubcooledBoiling.html\">Void fraction</a> (web page).</p>
</html>"));
end x_SubcooledBoiling;
