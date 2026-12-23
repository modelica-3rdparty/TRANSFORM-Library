within TRANSFORM.Fluid.Volumes.ClosureModels.MassTransfer.Evaporation.Functions;
function v_Stokes "Bubble terminal velocity using Stokes solution"
  input SI.Length d_e "Equivalent bubble diameter as a sphere";
  input SI.Density rho_l "Liquid density";
  input SI.Density rho_v "Vapor density";
  input SI.DynamicViscosity mu_l "Liquid dynamic viscosity";
  input SI.Acceleration g = Modelica.Constants.g_n "Acceleration due to gravity";
  output SI.Velocity v "Bubble terminal velocity";
algorithm
  v :=g*d_e*d_e*(rho_l - rho_v)/(18*mu_l);
  annotation (Documentation(info="<html>
<p>Rise velocity of a small bubble at which buoyancy and drag balance, by Stokes' law.</p>
<pre>v = g*d_e^2*(rho_l - rho_v)/(18*mu_l)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The law holds for creeping flow, <code>rho_l*v*d_e/mu_l &lt; 1</code>. A larger bubble rises more slowly than the law gives.</li>
</ul>
</html>"));
end v_Stokes;
