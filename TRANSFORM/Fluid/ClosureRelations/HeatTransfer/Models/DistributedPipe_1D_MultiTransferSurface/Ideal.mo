within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Ideal "Ideal | Wall at the fluid temperature"
  extends PartialIdeal;
equation
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
      Ts_wall[i,j] = Ts_fluid[i];
      alphas[i,j] = Modelica.Constants.inf;
      Nus[i,j] = Modelica.Constants.inf;
    end for;
  end for;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Wall and fluid have the same temperature, whatever the heat flow. Use it where the resistance between fluid and wall does not matter.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The heat flow follows from the balances of wall and fluid. <code>alphas</code> and <code>Nus</code> are only a very large number.</li>
<li>A fixed temperature or a heat capacity directly at the wall also sets the temperature of the fluid, so only one side can have a prescribed start temperature. With a fixed wall temperature, start the fluid at that temperature and set <code>energyDynamics</code> of the pipe to <code>DynamicFreeInitial</code>; a heat capacity can keep its start temperature if the fluid is set this way.</li>
</ul>
</html>"));
end Ideal;
