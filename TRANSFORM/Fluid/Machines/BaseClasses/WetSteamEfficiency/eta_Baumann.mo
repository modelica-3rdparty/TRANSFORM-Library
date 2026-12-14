within TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency;
model eta_Baumann "Baumann | eta_nominal*(1 - alpha*mean moisture)"
  extends TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency.Partial_eta;
  parameter SI.Efficiency alpha = 1.0 "Baumann factor";
equation
  eta = eta_nominal*(1-alpha*(1-0.5*(x_abs_in+x_abs_out)));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Baumann's rule for the loss of efficiency in wet steam [Leyzerovich2005, p. 69]. The moisture is the mean of inlet and outlet, so <code>eta_nominal</code> is the efficiency with dry steam at both.</p>
<h4>References</h4>
<p>[Leyzerovich2005] Leyzerovich, A. <i>Wet-Steam Turbines for Nuclear Power Plants</i>. PennWell, 2005.</p>
</html>"));
end eta_Baumann;
