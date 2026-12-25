within TRANSFORM.Utilities.Visualizers.Outputs;
model Bar "Upright bar that is filled according to a number"
  extends BaseClasses.Scaling;
  parameter Boolean hideConnector=false "= true to show input_Value, false to show the connector Value"
    annotation (choices(checkBox=true), Evaluate=true);
  input Real input_Value=0 "Number shown with hideConnector = true" annotation (Dialog(enable=hideConnector));
  Modelica.Blocks.Interfaces.RealInput Value if not hideConnector "Number shown with hideConnector = false" annotation (Placement(
        transformation(extent={{-140,-20},{-100,20}}), iconTransformation(extent={{-120,-10},{-100,10}})));
  Real y "Number shown";
protected
  Modelica.Blocks.Interfaces.RealInput source "Number from the chosen source";
equation
  connect(Value, source);
  if hideConnector then
    source = input_Value;
  end if;
  scaled = source;
  y = scaled;
  annotation (
    defaultComponentName="bar",
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{20,-100},{100,100}},
          lineColor={0,0,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent=DynamicSelect({{20,-100},{100,0}}, {{20,-100},{100,if unScaled > 1 then 100 else (if unScaled > 0 then -100 + 200*unScaled else -100)}}),
          lineColor={0,0,255},
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,60},{14,100}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Right,
          textString=DynamicSelect("%max", String(max, significantDigits=4))),
        Text(
          extent={{-100,-100},{14,-60}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Right,
          textString=DynamicSelect("%min", String(min, significantDigits=4)))}),
    Documentation(info="<html>
<p>Shows a number, such as the level of a tank, as the filled part of an upright bar with the two ends of the scale beside it. No result of the model depends on it.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The bar is empty at and below <code>min</code> and full at and above <code>max</code>; it does not show that a number is outside. <code>unScaled</code> does.</li>
<li><code>min</code> may be larger than <code>max</code>: the bar then fills as the number falls.</li>
<li>If both ends are equal, the bar stays empty.</li>
<li>The ends of the scale are written with four digits: 273.15 appears as 273.1 or 273.2.</li>
<li>The number has no unit. Convert it before, if it should be shown in another unit.</li>
</ul>
<h4>Use</h4>
<p>Connect <code>Value</code>, or set <code>hideConnector = true</code> and give <code>input_Value</code>.</p>
</html>"));
end Bar;
