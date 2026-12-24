within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation;
record dp_IN_var "Fluid properties at both ports, input record of dp_DP and dp_MFLOW"
  extends TRANSFORM.Icons.Record;
  SI.Density rho_a "Density at port_a";
  SI.Density rho_b "Density at port_b";
  SI.DynamicViscosity mu_a "Dynamic viscosity at port_a";
  SI.DynamicViscosity mu_b "Dynamic viscosity at port_b";
  annotation (Documentation(info="<html>
<p>Input of <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation.dp_DP\">dp_DP</a> and <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation.dp_MFLOW\">dp_MFLOW</a>: density and viscosity at both ends of the pipe. Which end counts depends on the direction of flow.</p>
</html>"));
end dp_IN_var;
