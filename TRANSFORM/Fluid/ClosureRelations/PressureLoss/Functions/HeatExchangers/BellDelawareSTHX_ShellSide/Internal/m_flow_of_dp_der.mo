within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide.Internal;
function m_flow_of_dp_der "Derivative of m_flow_of_dp"
  extends TRANSFORM.Icons.Function;
  input TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell "Shell, baffles and tubes";
  input SI.Density rho "Density";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.DynamicViscosity mu_w "Dynamic viscosity at the wall temperature";
  input SI.PressureDifference dp "Pressure loss";
  input Real drho "Derivative of rho";
  input Real dmu "Derivative of mu";
  input Real dmu_w "Derivative of mu_w";
  input Real ddp "Derivative of dp";
  output Real dm_flow "Derivative of m_flow";
protected
  Real ddp_properties "Part of the derivative of dp that comes from the properties";
  Real ddp_dm_flow(unit="Pa.s/kg") "Derivative of dp with respect to m_flow";
algorithm
  (ddp_properties,ddp_dm_flow) := dp_properties_der(shell, rho, mu, mu_w, m_flow_of_dp(shell, rho, mu, mu_w, dp), drho, dmu, dmu_w);
  dm_flow := (ddp - ddp_properties)/ddp_dm_flow;
end m_flow_of_dp_der;
