within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarAndQuadraticTurbulent_MSL;
function dp_MFLOW_staticHead
  "Return mass flow rate m_flow as function of pressure loss dp, i.e., m_flow = f(dp), due to wall friction and static head"
  //input records
  input dp_IN_con IN_con "Geometry and constants of the friction relation"
    annotation (Dialog(group="Constant inputs"));
  input dp_IN_var IN_var "Fluid properties at both ports"
    annotation (Dialog(group="Variable inputs"));
  input SI.Pressure dp "Pressure loss"
    annotation (Dialog(group="Input"));
  input SI.AbsolutePressure dp_small=1
    "Regularization of zero flow if |dp| < dp_small";
  input Real g_times_height_ab
    "Gravity times (Height(port_b) - Height(port_a))";
  //Outputs
  output SI.MassFlowRate M_FLOW "Mass flow rate from port_a to port_b";
protected
  SI.Length diameter = 0.5*(IN_con.diameter_a+IN_con.diameter_b);
  SI.Area crossArea = 0.5*(IN_con.crossArea_a+IN_con.crossArea_b);
  SI.Height roughness = 0.5*(IN_con.roughness_a+IN_con.roughness_b);
  Real Delta = roughness/diameter "Relative roughness";
  SI.ReynoldsNumber Re1 = min(745*exp(if Delta <= 0.0065 then 1 else 0.0065/Delta), IN_con.Re_turbulent)
    "Boundary between laminar regime and transition";
  SI.ReynoldsNumber Re2 = Internal.Re_quadratic(Re1, IN_con.Re_turbulent, Delta)
    "Boundary between transition and turbulent regime";
  SI.Pressure dp_a
    "Upper end of regularization domain of the m_flow(dp) relation";
  SI.Pressure dp_b
    "Lower end of regularization domain of the m_flow(dp) relation";
  SI.MassFlowRate m_flow_a
    "Value at upper end of regularization domain";
  SI.MassFlowRate m_flow_b
    "Value at lower end of regularization domain";
  SI.MassFlowRate dm_flow_ddp_fric_a
    "Derivative at upper end of regularization domain";
  SI.MassFlowRate dm_flow_ddp_fric_b
    "Derivative at lower end of regularization domain";
  SI.Pressure dp_grav_a = g_times_height_ab*IN_var.rho_a
    "Static head if mass flows in design direction (a to b)";
  SI.Pressure dp_grav_b = g_times_height_ab*IN_var.rho_b
    "Static head if mass flows against design direction (b to a)";
  // Properly define zero mass flow conditions
  SI.MassFlowRate m_flow_zero = 0;
  SI.Pressure dp_zero = (dp_grav_a + dp_grav_b)/2;
  Real dm_flow_ddp_fric_zero;
algorithm
  assert(roughness > 1e-10,
    "roughness > 0 required for quadratic turbulent wall friction characteristic");
  dp_a := max(dp_grav_a, dp_grav_b)+dp_small;
  dp_b := min(dp_grav_a, dp_grav_b)-dp_small;
  if dp>=dp_a then
    // Positive flow outside regularization
    M_FLOW := Internal.m_flow_of_dp_fric(IN_con, IN_var, dp-dp_grav_a, Re1, Re2, Delta);
  elseif dp<=dp_b then
    // Negative flow outside regularization
    M_FLOW := Internal.m_flow_of_dp_fric(IN_con, IN_var, dp-dp_grav_b, Re1, Re2, Delta);
  else
    // Regularization parameters
    (m_flow_a, dm_flow_ddp_fric_a) := Internal.m_flow_of_dp_fric(IN_con, IN_var, dp_a-dp_grav_a, Re1, Re2, Delta);
    (m_flow_b, dm_flow_ddp_fric_b) := Internal.m_flow_of_dp_fric(IN_con, IN_var, dp_b-dp_grav_b, Re1, Re2, Delta);
    // Include a properly defined zero mass flow point
    // Obtain a suitable slope from the linear section slope c (value of m_flow is overwritten later)
    (M_FLOW,dm_flow_ddp_fric_zero) := TRANSFORM.Math.regFun3(
        dp_zero,
        dp_b,
        dp_a,
        m_flow_b,
        m_flow_a,
        dm_flow_ddp_fric_b,
        dm_flow_ddp_fric_a);
    // Do regularization
    if dp>dp_zero then
      M_FLOW := TRANSFORM.Math.regFun3(
          dp,
          dp_zero,
          dp_a,
          m_flow_zero,
          m_flow_a,
          dm_flow_ddp_fric_zero,
          dm_flow_ddp_fric_a);
    else
      M_FLOW := TRANSFORM.Math.regFun3(
          dp,
          dp_b,
          dp_zero,
          m_flow_b,
          m_flow_zero,
          dm_flow_ddp_fric_b,
          dm_flow_ddp_fric_zero);
    end if;
  end if;
  annotation (smoothOrder=1, Documentation(info="<html>
<p>Mass flow rate from the pressure difference over a circular pipe: the flow whose friction, quadratic in turbulent flow, is the pressure difference less the static head. The calculation is that of <code>Modelica.Fluid.Pipes.BaseClasses.WallFriction.LaminarAndQuadraticTurbulent.massFlowRate_dp_staticHead</code>.</p>
<p>The static head is <code>g_times_height_ab*rho</code> with the density at the port the fluid comes from. It is positive when <code>port_b</code> is the higher one. Friction is laminar, <code>lambda = 64/Re</code>, up to <code>Re = 745*exp(min(1, 0.0065*D/roughness))</code> and follows the quadratic law of <code>dp_DP</code> from <code>Re_turbulent</code> on. A cubic polynomial joins the two.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For pressure differences between the static heads of the two directions, and up to <code>dp_small</code> beyond them, a smooth curve replaces the law, also with equal densities and no height. The two agree if the static heads of the two directions are equal and the loss there is proportional to the flow, as in laminar flow; if the loss rises faster than the flow, the curve gives a smaller flow near zero. Keep <code>dp_small</code> well below the losses that matter. The flow is zero at the mean of the two heads.</li>
<li>In smooth pipes the quadratic law starts later than <code>Re_turbulent</code>, where the loss rises with the flow over the whole transition: below a relative roughness of 7.4e-5 with <code>Re_turbulent = 4000</code> (at 1e-6 from a Reynolds number of 6238 on) and below 3e-3 with 2300.</li>
<li>In very rough pipes the flow falls over a part of the transition while the pressure loss rises: above a relative roughness of about 0.02 with <code>Re_turbulent = 4000</code>, and in smoother pipes if <code>Re_turbulent</code> is higher. <code>LaminarTurbulent_MSLDetailed</code> does not have this fault.</li>
<li>Under the smooth curve and in the transition between laminar and turbulent flow it is not the inverse of <code>dp_DP_staticHead</code>.</li>
<li>The friction factor is that of an infinite Reynolds number. At moderate Reynolds numbers, above all in smooth pipes, true friction is higher.</li>
<li>For circular pipes only: friction follows from the diameter, and the cross-sectional areas in <code>IN_con</code> are not used.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/PressureLoss/Functions/TubesAndConduits/SinglePhase/LaminarAndQuadraticTurbulent_MSL/dp_MFLOW_staticHead.html\">Pressure drop and flow of a pipe</a> (web page).</p>
</html>"));
end dp_MFLOW_staticHead;
