within TRANSFORM.Utilities.Visualizers.Outputs;
model Bar "Bar that shows a value between min and max"
  extends TRANSFORM.Utilities.Visualizers.BaseClasses.Scaling;

  parameter Boolean hideConnector=false "= true to show input_Value, false to show Value";

  input Real input_Value=fromConnector "Value shown with hideConnector = true" annotation (Dialog(enable=hideConnector));
  Modelica.Blocks.Interfaces.RealInput Value if not hideConnector "Value shown with hideConnector = false" annotation (Placement(
        iconTransformation(extent={{-120,-10},{-100,10}}),transformation(extent={{-140,
            -20},{-100,20}})));
  Modelica.Blocks.Sources.RealExpression realExpression(y=input_Value) if hideConnector
    annotation (Placement(transformation(extent={{-20,-40},{0,-20}})));
  Real y=internalNode "Value shown";
protected
  constant Real fromConnector=0 "Dummy introduced to get nice dialogs";
  Modelica.Blocks.Interfaces.RealOutput internalNode
                                            annotation(Placement(transformation(
          extent={{60,-10},{80,10}}), iconTransformation(extent={{90,-10},{110,
            10}}, rotation=0)));
equation
  connect(Value, internalNode)
                    annotation (Line(
      points={{-120,0},{70,0}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(realExpression.y, internalNode)
                               annotation (Line(
      points={{1,-30},{20,-30},{20,0},{70,0}},
      color={0,0,127},
      smooth=Smooth.None));
  scaled = internalNode;
  annotation (__Dymola_structurallyIncomplete,Icon(coordinateSystem(
            preserveAspectRatio=true,  extent={{-100,-100},{100,100}}),
        graphics={
        Rectangle(
          extent={{0,-100},{100,100}},
          lineColor={0,0,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent=[0,-100; 100,DynamicSelect(0, min(max(unScaled, 0), 1)*200
               - 100)],
          lineColor={0,0,255},
          pattern=LinePattern.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,70},{0,130}},
          textColor={0,0,255},
          textString="%max"),
        Text(
          extent={{-100,-130},{0,-70}},
          textColor={0,0,255},
          textString="%min")}),
    Documentation(info="<html>
<p>Bar in the diagram that is filled from the bottom as a value goes from <code>min</code> to <code>max</code>. It only shows a value: no result of the model depends on it.</p>
<h4>Use</h4>
<ul>
<li>Connect <code>Value</code>, or set <code>hideConnector = true</code> and give <code>input_Value</code>.</li>
<li>A value outside the range shows an empty or a full bar. A tool may also report it, and the run goes on.</li>
</ul>
</html>"));
end Bar;
