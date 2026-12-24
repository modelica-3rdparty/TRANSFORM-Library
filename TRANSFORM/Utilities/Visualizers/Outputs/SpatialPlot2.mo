within TRANSFORM.Utilities.Visualizers.Outputs;
model SpatialPlot2 "Two curves through points, each with its own axes"
  input Real x1[:]={1} "Horizontal values for first curve" annotation (Dialog);
  input Real y1[size(x1, 1)]={1} "Vertical values for first curve"
    annotation (Dialog);
  input Real x2[:]=x1 "Horizontal values for second curve" annotation (Dialog);
  input Real y2[size(x2, 1)] "Vertical values for second curve"
    annotation (Dialog);
  parameter Real minX1=0 "Horizontal value at the left edge, first curve";
  parameter Real maxX1=1 "Horizontal value at the right edge, first curve";
  parameter Real minY1=0 "Vertical value at the lower edge, first curve";
  parameter Real maxY1=1 "Vertical value at the upper edge, first curve";
  parameter Real minX2=minX1 "Horizontal value at the left edge, second curve";
  parameter Real maxX2=maxX1 "Horizontal value at the right edge, second curve";
  parameter Real minY2=minY1 "Vertical value at the lower edge, second curve";
  parameter Real maxY2=maxY1 "Vertical value at the upper edge, second curve";
  parameter TRANSFORM.Utilities.Visualizers.BaseClasses.Color color1={255,0,0} "Color of the first curve" annotation (__Dymola_Hide=false);
  parameter TRANSFORM.Utilities.Visualizers.BaseClasses.Color color2={0,0,255} "Color of the second curve" annotation (__Dymola_Hide=false);

  TRANSFORM.Utilities.Visualizers.Outputs.PolyLine PolyLine1(
    x=x1,
    y=y1,
    minX=minX1,
    maxX=maxX1,
    minY=minY1,
    maxY=maxY1,
    color=color1) "First curve" annotation (__Dymola_layer="icon", Placement(transformation(extent={{-80,-80},{80,80}}, rotation=0)));
  TRANSFORM.Utilities.Visualizers.Outputs.PolyLine PolyLine2(
    x=x2,
    y=y2,
    minX=minX2,
    maxX=maxX2,
    minY=minY2,
    maxY=maxY2,
    color=color2) "Second curve" annotation (__Dymola_layer="icon", Placement(transformation(extent={{-80,-80},{80,80}}, rotation=0)));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}}), graphics={
        Rectangle(extent={{-80,80},{80,-80}}, lineColor={0,0,255}),
        Text(
          extent={{-92,-92},{-64,-84}},
          textColor={0,0,255},
          textString="%minX1"),
        Text(
          extent={{66,-92},{96,-84}},
          textColor={0,0,255},
          textString="%maxX1"),
        Text(
          extent={{-92,-100},{-64,-92}},
          textColor={0,0,255},
          textString="%minX2"),
        Text(
          extent={{66,-100},{96,-92}},
          textColor={0,0,255},
          textString="%maxX2"),
        Text(
          extent={{-100,-84},{-74,-76}},
          textColor={0,0,255},
          textString="%minY1"),
        Text(
          extent={{-100,76},{-74,84}},
          textColor={0,0,255},
          textString="%maxY1"),
        Text(
          extent={{76,-84},{102,-76}},
          textColor={0,0,255},
          textString="%minY2"),
        Text(
          extent={{76,76},{102,84}},
          textColor={0,0,255},
          textString="%maxY2"),
        Line(points={{-80,-80},{-80,80}}, color={0,0,255}),
        Line(points={{80,-80},{80,80}}, color={0,0,255})}),
    Documentation(info="<html>
<p>As <a href=\"modelica://TRANSFORM.Utilities.Visualizers.Outputs.SpatialPlot\">SpatialPlot</a> with a second curve, for example the two fluids of a heat exchanger. No result of the model depends on it.</p>
<h4>Use</h4>
<ul>
<li>The second curve has its own axes, whose values stand on the right and in the second line below. They are those of the first curve until they are set.</li>
<li>Give <code>x2</code> if the second curve has another number of points than the first.</li>
</ul>
</html>"));

end SpatialPlot2;
