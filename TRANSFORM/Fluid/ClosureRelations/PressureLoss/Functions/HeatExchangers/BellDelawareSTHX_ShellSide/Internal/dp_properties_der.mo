within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide.Internal;
function dp_properties_der "Change of the pressure loss with the fluid properties at a given flow"
  extends TRANSFORM.Icons.Function;
  input TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell "Shell, baffles and tubes";
  input SI.Density rho "Density";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.DynamicViscosity mu_w "Dynamic viscosity at the wall temperature";
  input SI.MassFlowRate m_flow "Mass flow rate";
  input Real drho "Derivative of rho";
  input Real dmu "Derivative of mu";
  input Real dmu_w "Derivative of mu_w";
  output Real ddp "Part of the derivative of dp that comes from the properties";
  output Real ddp_dm_flow(unit="Pa.s/kg") "Derivative of dp with respect to m_flow";
protected
  constant Real h = 1e-5 "Relative step of mu_w";
  SI.PressureDifference dp;
  Real dp_mu_w "mu_w times the derivative with respect to mu_w";
algorithm
  (dp,ddp_dm_flow) := dp_ddp_of_m_flow(shell, rho, mu, mu_w, m_flow);
  // Central difference: the loss is a smooth power law of mu_w
  dp_mu_w := (dp_ddp_of_m_flow(shell, rho, mu, mu_w*(1 + h), m_flow) - dp_ddp_of_m_flow(shell, rho, mu, mu_w*(1 - h), m_flow))/(2*h);
  // rho*dp is homogeneous of degree 2 in mu, mu_w and m_flow, which gives the derivative with respect to mu
  ddp := -dp/rho*drho + (2*dp - m_flow*ddp_dm_flow - dp_mu_w)/mu*dmu + dp_mu_w/mu_w*dmu_w;
  annotation (Documentation(info="<html>
<p>The two parts of the derivative of <code>dp_of_m_flow</code>: <code>ddp</code>, the change of the pressure loss with the density and the two viscosities while the flow is held, and <code>ddp_dm_flow</code>, the slope against the mass flow rate. Used inside <code>dp_of_m_flow_der</code> and <code>m_flow_of_dp_der</code>.</p>
</html>"));
end dp_properties_der;
