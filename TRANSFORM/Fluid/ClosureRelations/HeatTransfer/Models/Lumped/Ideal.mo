within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped;
model Ideal "Ideal | Wall at the fluid temperature"
  extends PartialIdeal;
equation
  for i in 1:nSurfaces loop
    Ts_wall[i] = T_fluid;
    alphas[i] = Modelica.Constants.inf;
    Nus[i] = Modelica.Constants.inf;
  end for;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Wall and fluid of a volume have the same temperature, whatever the heat flow. Use it where the resistance between fluid and wall does not matter.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The heat flow follows from the balances of wall and fluid. <code>alphas</code> and <code>Nus</code> are only a very large number.</li>
<li>A fixed temperature or a heat capacity directly at the wall also sets the temperature of the fluid, so only one side can have a prescribed start temperature.</li>
</ul>
</html>"));
end Ideal;
