within TRANSFORM.Fluid.Machines;
model Pump_PressureBooster
  "Ideal pump model with a set outlet pressure or pressure rise"
  replaceable package Medium =
    Modelica.Media.Interfaces.PartialMedium "Medium model"
    annotation(choicesAllMatching = true);
  parameter Boolean use_input=false "= true to take the pressure from in_p, false from p_nominal" annotation(choices(checkBox=true));
  parameter Boolean use_dp=false "= true if p_nominal and in_p are the pressure rise port_b.p - port_a.p, false if they are the outlet pressure" annotation(Evaluate=true, choices(checkBox=true));
  parameter SI.Pressure p_nominal=1e5 "Nominal outlet pressure, or pressure rise with use_dp = true";
  parameter Boolean allowFlowReversal=true
    "= true to allow flow reversal, false restricts to design direction" annotation(Dialog(tab="Advanced"));
  SI.Pressure p "Outlet pressure";
  Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium, m_flow(
        min=if allowFlowReversal then -Modelica.Constants.inf else 0)) "Inlet (suction) port"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  Interfaces.FluidPort_State port_b(
                                   redeclare package Medium = Medium, m_flow(
        max=if allowFlowReversal then +Modelica.Constants.inf else 0)) "Outlet (discharge) port"
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
  Modelica.Blocks.Interfaces.RealInput in_p = p_internal
                                             if use_input "Outlet pressure, or pressure rise with use_dp = true [Pa]" annotation (Placement(
        transformation(
        origin={0,80},
        extent={{-20,-20},{20,20}},
        rotation=270), iconTransformation(
        extent={{-13,-13},{13,13}},
        rotation=270,
        origin={0,73})));
protected
  SI.Pressure p_internal;
equation
  if not use_input then
    p_internal =p_nominal;
  end if;
  p = if use_dp then port_a.p + p_internal else p_internal;
  port_a.m_flow + port_b.m_flow = 0;
  port_b.p = p;
  // Balance Equations
  port_a.h_outflow = inStream(port_b.h_outflow);
  port_b.h_outflow = inStream(port_a.h_outflow);
  port_a.Xi_outflow = inStream(port_b.Xi_outflow);
  port_b.Xi_outflow = inStream(port_a.Xi_outflow);
  port_a.C_outflow = inStream(port_b.C_outflow);
  port_b.C_outflow = inStream(port_a.C_outflow);
  annotation (defaultComponentName="pump",
    Icon(graphics={
        Rectangle(
          extent={{-80,30},{-40,-30}},
          lineColor={0,0,0},
          fillColor={0,127,255},
          fillPattern=FillPattern.HorizontalCylinder),
        Rectangle(
          extent={{-2,60},{80,0}},
          lineColor={0,0,0},
          fillColor={0,127,255},
          fillPattern=FillPattern.HorizontalCylinder),
        Ellipse(
          extent={{60,60},{-60,-60}},
          lineColor={0,0,0},
          fillColor={0,128,255},
          fillPattern=FillPattern.Sphere),
        Polygon(
          points={{-20,20},{-20,-22},{30,0},{-20,20}},
          lineColor={0,0,0},
          pattern=LinePattern.None,
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={255,255,255}),
                   Text(extent={{-22,18},{28,-14}},
          textColor={0,0,0},
          textString="p")}),
    Documentation(info="<html>
<p>An ideal pump that fixes the pressure at <code>port_b</code>, or the pressure rise from <code>port_a</code> to <code>port_b</code>; the rest of the circuit sets the flow rate. The fluid passes with its enthalpy unchanged, so neither the pump power nor the heating of the fluid is computed; use <code>Pump</code> where they matter.</p>
<h4>Use</h4>
<ul>
<li>The pressure at <code>port_b</code> is <code>p_nominal</code>, or <code>in_p</code> in Pa with <code>use_input = true</code>. Put a resistance or a pipe between this port and a volume.</li>
<li>With <code>use_dp = true</code> the same value is the pressure rise, and the outlet pressure follows the inlet pressure. The resistance can then be on either side. In a closed loop another component must then set the pressure level.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Machines/Pump_PressureBooster.html\">Pump with curves, flow from head</a> (web page).</p>
</html>",
        revisions="<html>
<ul>
<li><i>18 Mar 2005</i>
    by Francesco Casella:<br>
       First release.</li>
</ul>
</html>"));
end Pump_PressureBooster;
