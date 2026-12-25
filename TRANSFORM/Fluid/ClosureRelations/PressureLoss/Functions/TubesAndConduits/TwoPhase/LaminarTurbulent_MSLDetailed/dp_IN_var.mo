within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed;
record dp_IN_var "Fluid properties at both ports, input record of dp_DP and dp_MFLOW"
  extends TRANSFORM.Icons.Record;
  SI.Density rho_a "Density of the mixture at port_a";
  SI.Density rho_b "Density of the mixture at port_b";
  SI.Density rho_lsat_a "Liquid density at port_a, not used";
  SI.Density rho_lsat_b "Liquid density at port_b, not used";
  SI.Density rho_vsat_a "Vapor density at port_a, not used";
  SI.Density rho_vsat_b "Vapor density at port_b, not used";
  SI.DynamicViscosity mu_a "Dynamic viscosity of the mixture at port_a";
  SI.DynamicViscosity mu_b "Dynamic viscosity of the mixture at port_b";
  SI.DynamicViscosity mu_lsat_a "Liquid dynamic viscosity at port_a, not used";
  SI.DynamicViscosity mu_lsat_b "Liquid dynamic viscosity at port_b, not used";
  SI.DynamicViscosity mu_vsat_a "Vapor dynamic viscosity at port_a, not used";
  SI.DynamicViscosity mu_vsat_b "Vapor dynamic viscosity at port_b, not used";
  SItf.NonDim x_abs_a "Absolute quality at port_a, not used";
  SItf.NonDim x_abs_b "Absolute quality at port_b, not used";
  annotation (Documentation(info="<html>
<p>Input of <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_DP\">dp_DP</a> and <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed.dp_MFLOW\">dp_MFLOW</a>: density and viscosity of the mixture of liquid and vapor at both ends of the pipe. The properties of the separate phases and the quality have no effect in these two functions; they are there for relations that need them.</p>
</html>"));
end dp_IN_var;
