within TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions;
function alphaV_DriftFlux "Void fraction of an upward flow of liquid and vapor (drift flux, Zuber and Findlay)"
  extends Modelica.Icons.Function;
  input SI.QualityFactor x_abs "Absolute mass quality of secondary phase";
  input SItf.MassFlux G "Mass flux";
  input SI.Density rho_p "Primary phase density (e.g., liquid density)";
  input SI.Density rho_s "Secondary phase density (e.g., vapor density)";
  input SI.SurfaceTension sigma "Surface tension";
  input SItf.NonDim C_0=1.2 "Distribution parameter: above 1 where bubbles gather in the fast middle of the pipe";
  input SI.Velocity v_drift=1.53*(sigma*Modelica.Constants.g_n*max(0, rho_p - rho_s)/rho_p^2)^0.25 "Velocity of the vapor relative to the mixture";
  output SItf.VoidFraction alphaV "Void fraction";
algorithm
  alphaV := x_abs*abs(G)/max(Modelica.Constants.eps, C_0*(x_abs + (1 - x_abs)*rho_s/rho_p)*abs(G) + rho_s*v_drift);
  annotation (Documentation(info="<html>
<p>Void fraction from the mass quality and the mass flux, with the vapor faster than the mixture for two reasons: bubbles gather in the fast middle of the pipe, and they rise through the liquid [Zuber1965].</p>
<h4>Equations</h4>
<pre>alphaV = x_abs*G/(C_0*(x_abs + (1 - x_abs)*rho_s/rho_p)*G + rho_s*v_drift)
v_drift = 1.53*(sigma*g_n*(rho_p - rho_s)/rho_p^2)^0.25</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>For bubbly flow upward in a vertical pipe. For slug flow give <code>v_drift = 0.35*sqrt(g_n*(rho_p - rho_s)*D/rho_p)</code> with the diameter <code>D</code>.</li>
<li>Downward flow is calculated like upward flow. With the flow at rest the result is 0 at any quality.</li>
<li>At a quality of 1 the result is about 1/<code>C_0</code>, not 1: do not use it for a flow that is mostly vapor.</li>
</ul>
<h4>Use</h4>
<ul>
<li>For a heated flow below or near boiling take <code>x_abs</code> from <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions.x_SubcooledBoiling\">x_SubcooledBoiling</a>.</li>
</ul>
<h4>References</h4>
<p>[Zuber1965] N. Zuber, J. A. Findlay. Average volumetric concentration in two-phase flow systems. <i>J. Heat Transfer</i> 87, 453-468, 1965.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/VoidFraction/Functions/alphaV_DriftFlux.html\">Void fraction</a> (web page).</p>
</html>"));
end alphaV_DriftFlux;
