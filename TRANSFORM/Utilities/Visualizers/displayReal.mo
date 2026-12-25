within TRANSFORM.Utilities.Visualizers;
model displayReal "Shows a number in the diagram"
  parameter Boolean use_port=false "= true to show u, false to show val"
    annotation (choices(checkBox=true), Evaluate=true);
  input Real val=0.0 "Value shown with use_port = false" annotation (Dialog(enable=not use_port));
  parameter Integer precision(min=0) = 0 "# of decimals displayed";
  parameter String unitLabel="" "Text behind the number, such as the unit";

  Modelica.Blocks.Interfaces.RealInput u if use_port
    "Value shown with use_port = true" annotation (
      HideResult=true, Placement(transformation(extent={{-130,-15},{-100,15}})));
  Modelica.Blocks.Interfaces.RealOutput y "Value shown";
equation
  if use_port then
    connect(u, y);
  else
    y = val;
  end if;
  annotation (
    defaultComponentName="display",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
        graphics={Rectangle(
          extent={{100,50},{-100,-50}},
          lineColor={0,0,255},
          fillColor={236,230,228},
          fillPattern=FillPattern.Solid,
          borderPattern=BorderPattern.Sunken), Text(extent={{-100,-36},{100,36}},
            textString=DynamicSelect("0.0", String(y, format="1." +
              String(precision) + "f"))),
        Text(
          extent={{110,36},{260,-32}},
          textColor={0,0,0},
          textString="%{unitLabel}",
          horizontalAlignment=TextAlignment.Left)}),
    Diagram(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}})),
    Documentation(info="<html>
<p>Shows a number in the diagram, with a unit behind it. No result of the model depends on it.</p>
<h4>Use</h4>
<ul>
<li>Give <code>val</code>, or set <code>use_port = true</code> and connect <code>u</code>.</li>
<li><code>unitLabel</code> is only text: the number is shown in the unit in which it is given, so a pressure in Pa needs a factor to be shown in bar.</li>
</ul>
</html>"));
end displayReal;
