within TRANSFORM.Utilities.Visualizers.Inputs;
model NumericInputIO "Field in the diagram to type a number during a run"
  parameter String label="" "Text above the field";
  parameter Integer precision(min=0) = 3 "# of decimals displayed";
  parameter Real max=0 "Largest number, no limits if not above min";
  parameter Real min=0 "Smallest number, no limits if not below max";
  // __Dymola_DDE lets Dymola accept Value without an equation and keep its start value; Dymola then ignores a binding without a message and refuses an outside equation.
  // No equation here: any would exclude a binding or an outside equation for Value. Limits of zero length would exclude every number but one
  Modelica.Blocks.Interfaces.RealOutput Value(
    min=if max > min then min else -Modelica.Constants.inf,
    max=if max > min then max else Modelica.Constants.inf) "Number in the field" annotation (__Dymola_DDE, Placement(transformation(extent={{90,-10},{110,10}})));
  annotation (
    defaultComponentName="numericInputIO",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{-96,-52},{88,34}},
          lineColor={95,95,95},
          fillColor={225,225,225},
          fillPattern=FillPattern.Solid,
          borderPattern=BorderPattern.Sunken,
          interaction={OnMouseDownEditReal(Value)}),
        Text(
          extent={{-86,-42},{78,24}},
          textColor={0,0,0},
          textString=DynamicSelect("0", String(Value, format="1." + String(precision) + "f")),
          interaction={OnMouseDownEditReal(Value)}),
        Text(
          extent={{-96,44},{88,84}},
          textColor={0,0,0},
          textString="%label")}),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
    Documentation(info="<html>
<p>A field in the diagram for a number that is set from outside the model. The number leaves through the connector <code>Value</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The class has no equation for <code>Value</code>. Whether a model without one is accepted, and whether the number can be typed in the diagram during a run, depends on the tool.</li>
<li>A tool that accepts it treats <code>Value</code> as an input of the whole model, which keeps its start value until it is changed.</li>
<li>A new number acts as a step at once. The model has to stand it.</li>
<li>The field shows rounded decimals; <code>Value</code> is not rounded.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Set <code>Value(start = ...)</code> for the number at the start of an interactive run.</li>
<li>Dymola ignores a binding, <code>Value = ...</code>, without a message and keeps the start value. OpenModelica needs a binding or an outside equation. For the same number in both, write <code>Value(start = 5) = 5</code>.</li>
<li><code>min</code> and <code>max</code> limit the number only if <code>max</code> is the larger one.</li>
</ul>
</html>"));
end NumericInputIO;
