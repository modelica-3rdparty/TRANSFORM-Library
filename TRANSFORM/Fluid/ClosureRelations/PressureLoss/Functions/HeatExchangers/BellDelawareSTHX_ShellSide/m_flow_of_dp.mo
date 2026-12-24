within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide;
function m_flow_of_dp "Mass flow rate from the pressure loss of the whole shell side"
  extends TRANSFORM.Icons.Function;
  input TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell "Shell, baffles and tubes";
  input SI.Density rho "Density";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  input SI.DynamicViscosity mu_w "Dynamic viscosity at the wall temperature";
  input SI.PressureDifference dp "Pressure loss, positive for flow from port a to port b";
  output SI.MassFlowRate m_flow "Mass flow rate, positive from port a to port b";
protected
  Real sign_dp = if dp >= 0 then 1 else -1;
  SI.MassFlowRate m "Magnitude of the mass flow rate";
  SI.PressureDifference dp_m "Pressure loss at m";
  Real ddp_dm(unit="Pa.s/kg") "Derivative of the pressure loss at m";
  Real ratio "Next over last value of m";
  Integer i "# of iterations";
algorithm
  if dp == 0 then
    m_flow := 0;
  else
    // Newton steps in the logarithms of loss and flow: up to mu_w/mu of 30 the slope there stays between about 0.2 and 3
    m := 1e3*mu*shell.S*shell.D_i/(4*shell.d_o);
    ratio := 2;
    i := 0;
    while abs(ratio - 1) > 1e-12 and i < 50 loop
      (dp_m,ddp_dm) := Internal.dp_ddp_of_m_flow(shell, rho, mu, mu_w, sign_dp*m);
      ratio := (dp/dp_m)^(sign_dp*dp_m/(m*ddp_dm));
      m := m*ratio;
      i := i + 1;
    end while;
    assert(abs(ratio - 1) < 1e-6, "No mass flow rate found for the pressure loss of the baffled shell: check the entries of the record and the wall temperature (mu_w/mu above 30 is outside the range of this function)");
    m_flow := sign_dp*m;
  end if;
  annotation (smoothOrder=1, derivative(noDerivative=shell)=Internal.m_flow_of_dp_der, Documentation(info="<html>
<p>Inverse of <code>dp_of_m_flow</code>: the mass flow rate for which the friction loss of the shell side is <code>dp</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For a viscosity ratio <code>mu_w/mu</code> of up to about 30, if the tube pitches are at least 1.2 tube diameters. Outside this range, for a Reynolds number of about 100 and below, there can be several flows with the same loss: the function then returns one of them, or stops with a message.</li>
</ul>
</html>"));
end m_flow_of_dp;
