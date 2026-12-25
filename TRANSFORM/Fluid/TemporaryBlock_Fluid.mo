within TRANSFORM.Fluid;
model TemporaryBlock_Fluid
  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
    "Medium in the component" annotation (choicesAllMatching=true);

  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}}),
        iconTransformation(extent={{-80,-10},{-60,10}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium)
    annotation (Placement(transformation(extent={{60,-10},{80,10}}),
        iconTransformation(extent={{60,-10},{80,10}})));

  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));

equation

  port_a.m_flow + port_b.m_flow = 0;
  port_a.p = port_b.p;

  // Stream variables balance
  port_a.h_outflow = inStream(port_b.h_outflow);
  port_b.h_outflow = inStream(port_a.h_outflow);
  port_a.Xi_outflow = inStream(port_b.Xi_outflow);
  port_b.Xi_outflow = inStream(port_a.Xi_outflow);
  port_a.C_outflow = inStream(port_b.C_outflow);
  port_b.C_outflow = inStream(port_a.C_outflow);
  annotation (defaultComponentName="temporary",Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-60,60},{60,-60}},
          lineThickness=1,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName)),
        Line(
          points={{-60,0},{60,0}},
          color={28,108,200},
          thickness=1)}),    Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Placeholder for a fluid component that is not chosen yet. It keeps the place and the connections in a diagram, so that the rest of the model can be built and run before.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The fluid passes through unchanged, in both directions: no pressure loss, no static head, no heat and no storage.</li>
</ul>
<h4>Use</h4>
<ul>
<li>It joins the pressures on both sides. Between two components that both define a pressure, such as volumes, use a flow resistance instead.</li>
</ul>
</html>"));
end TemporaryBlock_Fluid;
