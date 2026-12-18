within TRANSFORM.Fluid.FittingsAndResistances;
model NominalLoss "Quadratic pressure loss model set by a nominal operating point"
  extends BaseClasses.PartialResistance;
  parameter Boolean from_dp=true "= true to use m_flow = f(dp), false dp = f(m_flow)"
    annotation (Dialog(tab="Advanced"));
  parameter SI.PressureDifference dp_nominal=0.1e5 "Nominal pressure drop";
  parameter SI.MassFlowRate m_flow_nominal=1.0
    "Nominal mass flow rate";
  parameter Real deltax=0.01 "Width of the smoothing around zero flow"
    annotation (Dialog(tab="Advanced"));
  parameter SI.Density d_nominal=Medium.density(Medium.setState_pTX(
      p_nominal,
      T_nominal,
      Medium.X_default)) "Nominal density";
  parameter SI.Pressure p_nominal=1e5 "Nominal inlet pressure";
  parameter SI.Temperature T_nominal=298.15
    "Nominal inlet temperature";
  SI.Density d(start=100.0) "Inlet density";
  SI.Temperature T(start=T_nominal) "Inlet temperature";
equation
  d = Medium.density(state);
  T = Medium.temperature(state);
  if from_dp then
    port_a.m_flow = m_flow_nominal*TRANSFORM.Math.regRoot_cinterp(dp/dp_nominal*d
      /d_nominal, deltax);
  else
    dp = dp_nominal*d_nominal*port_a.m_flow*abs(port_a.m_flow)/(m_flow_nominal*m_flow_nominal*d);
  end if;
  annotation (defaultComponentName="generic",
        Icon(coordinateSystem(preserveAspectRatio=false), graphics={Text(
          extent={{-30,-50},{30,-70}},
          textColor={0,0,0},
          textString="Set Nominal")}),
        Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Pressure loss that grows with the square of the flow through a known operating point, such as a measured or rated pressure drop of a component.</p>
<h4>Equations</h4>
<p><code>dp = dp_nominal*(m_flow/m_flow_nominal)^2*d_nominal/d</code> with the sign of <code>m_flow</code>, with the inlet density <code>d</code>. Which density is used at reversed flow is on <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistance\">BaseClasses.PartialResistance</a>.</p>
<h4>Use</h4>
<ul>
<li>If the loss follows from a shape, use the fitting for it, such as <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.Elbow\">Elbow</a> or <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.Orifice\">Orifice</a>.</li>
<li><a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance\">SpecifiedResistance</a> has a loss in proportion to the flow, <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.PressureLoss\">PressureLoss</a> a loss that does not depend on it.</li>
</ul>
</html>"));
end NominalLoss;
