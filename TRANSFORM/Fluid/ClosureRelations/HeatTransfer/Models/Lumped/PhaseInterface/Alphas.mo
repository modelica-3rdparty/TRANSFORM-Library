within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped.PhaseInterface;
model Alphas "User specified | Heat transfer coefficient alpha"
  extends PartialPhaseInterface;
  input SI.CoefficientOfHeatTransfer alpha0=0 "Coefficient of heat transfer"
    annotation (Dialog(group="Inputs"));
equation
  alpha = alpha0;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat flow through the surface between the liquid and the vapor in a vessel, with a coefficient that you give.</p>
<h4>Equations</h4>
<pre>Q_flow = alpha*surfaceArea*(port_liquid.T - port_vapor.T)</pre>
<h4>Use</h4>
<ul>
<li>Set <code>alpha0</code>: with the default, no heat passes.</li>
<li>The heat flow is positive from the liquid to the vapor. The temperatures are those at the two ports, not those of the states.</li>
</ul>
</html>"));
end Alphas;
