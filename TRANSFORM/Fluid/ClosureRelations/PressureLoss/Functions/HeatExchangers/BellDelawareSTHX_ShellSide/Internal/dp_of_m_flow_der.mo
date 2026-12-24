within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide.Internal;
function dp_of_m_flow_der "Derivative of dp_of_m_flow"
  extends TRANSFORM.Icons.Function;
  input TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell "Shell, baffles and tubes";
  input SI.Density rho "Density";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.DynamicViscosity mu_w "Dynamic viscosity at the wall temperature";
  input SI.MassFlowRate m_flow "Mass flow rate";
  input Real drho "Derivative of rho";
  input Real dmu "Derivative of mu";
  input Real dmu_w "Derivative of mu_w";
  input Real dm_flow "Derivative of m_flow";
  output Real ddp "Derivative of dp";
protected
  Real ddp_dm_flow(unit="Pa.s/kg") "Derivative of dp with respect to m_flow";
algorithm
  (ddp,ddp_dm_flow) := dp_properties_der(shell, rho, mu, mu_w, m_flow, drho, dmu, dmu_w);
  ddp := ddp + ddp_dm_flow*dm_flow;
end dp_of_m_flow_der;
