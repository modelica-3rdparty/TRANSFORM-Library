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
end dp_IN_var;
