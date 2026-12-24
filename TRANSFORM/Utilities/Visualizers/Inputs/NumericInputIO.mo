within TRANSFORM.Utilities.Visualizers.Inputs;
model NumericInputIO "Field in the diagram to type a number during a run"
  parameter String label="" "Text above the field";
  parameter Integer precision(min=0) = 3 "# of decimals displayed";
  parameter Real max=0 "Largest number that can be typed";
  parameter Real min=0 "Smallest number that can be typed";
  parameter Real setting(min=min, max=max) = 0 "Number in the field, can be changed during an interactive run" annotation (Evaluate=false);
  Modelica.Blocks.Interfaces.RealOutput Value "Number in the field" annotation (Placement(transformation(extent={{90,-10},{110,10}})));
equation
  Value = setting;
  annotation (
    defaultComponentName="numericInputIO",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{-100,-40},{100,40}},
          lineColor={95,95,95},
          fillColor={225,225,225},
          fillPattern=FillPattern.Solid,
          borderPattern=BorderPattern.Sunken,
          interaction={OnMouseDownEditReal(setting)}),
        Text(
          extent={{-90,-30},{90,30}},
          textColor={0,0,0},
          textString=DynamicSelect("0", String(Value, format="1." + String(precision) + "f")),
          interaction={OnMouseDownEditReal(setting)}),
        Text(
          extent={{-100,50},{100,90}},
          textColor={0,0,0},
          textString="%label")}),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
    Documentation(info="<html>
<p>A number that can be changed in the diagram while the model runs: click the field and type a new one. It leaves through the connector <code>Value</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Typing in the field needs a tool with interactive simulation that supports input fields in a diagram. In any other run <code>Value</code> keeps the number given as <code>setting</code>.</li>
<li>A new number acts as a step at once. The model has to stand it.</li>
<li>The field shows rounded decimals; <code>Value</code> is not rounded.</li>
</ul>
<h4>Use</h4>
<p>Set <code>min</code> and <code>max</code> first: with both at the same number, only that number is allowed. <code>setting</code> has to lie between them.</p>
</html>"));
end NumericInputIO;
