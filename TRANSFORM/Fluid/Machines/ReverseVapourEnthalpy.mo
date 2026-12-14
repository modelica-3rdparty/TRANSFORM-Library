within TRANSFORM.Fluid.Machines;
model ReverseVapourEnthalpy
  "Flow element model that returns saturated vapor on reverse flow"
  replaceable package Medium = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium "Medium"
    annotation (choicesAllMatching=true);

  TRANSFORM.Fluid.Interfaces.FluidPort_State port_a(redeclare package Medium = Medium)
    "Machine side, where reverse flow leaves as saturated vapor"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium)
    "Downstream side, for example a condenser or a header"
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));

equation
  port_a.m_flow + port_b.m_flow = 0 "No storage";
  port_a.p = port_b.p "No pressure drop";
  port_b.h_outflow = inStream(port_a.h_outflow) "Forward: the upstream enthalpy passes through";
  port_a.h_outflow = Medium.dewEnthalpy(Medium.setSat_p(port_a.p))
    "Reverse: saturated vapour at the port pressure, whatever arrives from downstream";
  port_b.Xi_outflow = inStream(port_a.Xi_outflow);
  port_a.Xi_outflow = inStream(port_b.Xi_outflow);
  port_b.C_outflow = inStream(port_a.C_outflow);
  port_a.C_outflow = inStream(port_b.C_outflow);

  annotation (defaultComponentName="reverseVapour",
    Icon(graphics={Rectangle(extent={{-80,40},{80,-40}}, lineColor={0,127,255},
          fillColor={255,255,255}, fillPattern=FillPattern.Solid),
        Line(points={{-90,0},{-80,0}}, color={0,127,255}),
        Line(points={{80,0},{90,0}}, color={0,127,255}),
        Text(extent={{-76,30},{76,-30}}, textString="h_v <-", textColor={0,127,255}),
        Text(extent={{-150,90},{150,50}}, textString="%name", textColor={0,0,255})}),
    Documentation(info="<html>
<p>An element without storage or pressure drop between a steam machine and a two-phase volume. Forward flow, from <code>port_a</code> to <code>port_b</code>, keeps its enthalpy; reverse flow leaves <code>port_a</code> as saturated vapor, whatever arrives at <code>port_b</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Reverse flow does not conserve energy: the difference between the two enthalpies, times the flow, is created or destroyed here. Use it for small, short reverse flows only.</li>
<li>The pressure must stay below the critical pressure.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Put <code>port_a</code> at the exhaust of the machine and <code>port_b</code> at a lumped two-phase volume that can push flow back. Such a volume usually gives its bulk mixture, in a condenser mostly liquid, where a real exhaust draws steam.</li>
<li>Where possible, change the outflow of the volume itself, for example with <code>steamSpaceOutflow</code> of <code>Volumes.Condenser</code>; that conserves energy.</li>
</ul>
</html>"));
end ReverseVapourEnthalpy;
