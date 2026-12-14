within TRANSFORM.Blocks.Logical;
block SwitchHold "Takes u1 or u3 when u2 changes and holds the value"
  extends Modelica.Blocks.Icons.PartialBooleanBlock;
  Modelica.Blocks.Interfaces.RealInput u1
    "Value taken when u2 becomes true"
    annotation (Placement(transformation(extent={{-140,60},{-100,100}})));
  Modelica.Blocks.Interfaces.BooleanInput u2
    "Signal whose change updates the output"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealInput u3
    "Value taken when u2 becomes false"
    annotation (Placement(transformation(extent={{-140,-100},{-100,-60}})));
  Modelica.Blocks.Interfaces.RealOutput y "Value taken at the last change of u2"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

initial equation
  y = if u2 then u1 else u3;

equation
  when change(u2) then
    if u2 then
      y = pre(u1);
    else
      y = pre(u3);
    end if;
  end when;
  annotation (
    defaultComponentName="switch",
    Documentation(info="<html>
<p>At each change of <code>u2</code> the output takes the value that <code>u1</code> (<code>u2</code> becomes true) or <code>u3</code> (<code>u2</code> becomes false) has just before that instant, and holds it until the next change. Until the first change it holds the start value of <code>u1</code> or <code>u3</code>, chosen by <code>u2</code>. For an output that follows the selected input, use <a href=\"modelica://Modelica.Blocks.Logical.Switch\">Modelica.Blocks.Logical.Switch</a>.</p>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}),
        graphics={
        Line(points={{12,0},{100,0}}, color={0,0,127}),
        Line(points={{-100,0},{-40,0}}, color={255,0,255}),
        Line(points={{-100,-80},{-40,-80},{-40,-80}}, color={0,0,127}),
        Line(points={{-40,12},{-40,-12}}, color={255,0,255}),
        Line(points={{-100,80},{-38,80}}, color={0,0,127}),
        Line(
          points=DynamicSelect({{-38,80},{6,2}}, if u2 then {{-38,80},{6,2}}
               else {{-38,-80},{6,2}}),
          color={0,0,127},
          thickness=1),
        Ellipse(
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid,
          extent={{2,-8},{18,8}})}));
end SwitchHold;
