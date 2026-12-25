within TRANSFORM.Utilities.Visualizers.Outputs;
model SpatialPlot2 "Two curves in a frame, each with its own axes"
  input Real x1[:]={1} "Horizontal values of curve 1" annotation (Dialog);
  input Real y1[size(x1, 1)]={1} "Vertical values of curve 1" annotation (Dialog);
  input Real x2[:]=x1 "Horizontal values of curve 2" annotation (Dialog);
  input Real y2[size(x2, 1)]=y1 "Vertical values of curve 2" annotation (Dialog);
  parameter Real minX1=0 "Value at the left end of the horizontal axis of curve 1";
  parameter Real maxX1=1 "Value at the right end of the horizontal axis of curve 1";
  parameter Real minY1=0 "Value at the lower end of the vertical axis of curve 1";
  parameter Real maxY1=1 "Value at the upper end of the vertical axis of curve 1";
  parameter Real minX2=minX1 "Value at the left end of the horizontal axis of curve 2";
  parameter Real maxX2=maxX1 "Value at the right end of the horizontal axis of curve 2";
  parameter Real minY2=minY1 "Value at the lower end of the vertical axis of curve 2";
  parameter Real maxY2=maxY1 "Value at the upper end of the vertical axis of curve 2";
  parameter BaseClasses.Color color1={255,0,0} "Color of curve 1 and its axis values";
  parameter BaseClasses.Color color2={0,0,255} "Color of curve 2 and its axis values";
  PolyLine PolyLine1(
    x=x1,
    y=y1,
    minX=minX1,
    maxX=maxX1,
    minY=minY1,
    maxY=maxY1,
    color=color1) "Curve 1" annotation (Placement(transformation(extent={{-72,-64},{72,92}})));
  PolyLine PolyLine2(
    x=x2,
    y=y2,
    minX=minX2,
    maxX=maxX2,
    minY=minY2,
    maxY=maxY2,
    color=color2) "Curve 2" annotation (Placement(transformation(extent={{-72,-64},{72,92}})));
  // Public, because a tool may leave protected variables out of the result that moves the picture
  final Real curve1[size(x1, 1), 2]=[-72 .+ 144*PolyLine1.unScaledX, -64 .+ 156*PolyLine1.unScaledY] "Curve 1 in the coordinates of the icon";
  final Real curve2[size(x2, 1), 2]=[-72 .+ 144*PolyLine2.unScaledX, -64 .+ 156*PolyLine2.unScaledY] "Curve 2 in the coordinates of the icon";
  annotation (
    defaultComponentName="spatialPlot",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{-72,-64},{72,92}},
          lineColor={0,0,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(
          points=DynamicSelect({{-72,-48},{-36,22},{0,53},{36,69},{72,76}}, curve1),
          color=DynamicSelect({255,0,0}, color1)),
        Line(
          points=DynamicSelect({{-72,60},{-36,24},{0,-4},{36,-24},{72,-36}}, curve2),
          color=DynamicSelect({0,0,255}, color2)),
        Text(
          extent={{-100,80},{-74,92}},
          textColor=DynamicSelect({255,0,0}, color1),
          horizontalAlignment=TextAlignment.Right,
          textString=DynamicSelect("%maxY1", String(maxY1, significantDigits=4))),
        Text(
          extent={{-100,-64},{-74,-52}},
          textColor=DynamicSelect({255,0,0}, color1),
          horizontalAlignment=TextAlignment.Right,
          textString=DynamicSelect("%minY1", String(minY1, significantDigits=4))),
        Text(
          extent={{-72,-80},{-4,-68}},
          textColor=DynamicSelect({255,0,0}, color1),
          horizontalAlignment=TextAlignment.Left,
          textString=DynamicSelect("%minX1", String(minX1, significantDigits=4))),
        Text(
          extent={{4,-80},{72,-68}},
          textColor=DynamicSelect({255,0,0}, color1),
          horizontalAlignment=TextAlignment.Right,
          textString=DynamicSelect("%maxX1", String(maxX1, significantDigits=4))),
        Text(
          extent={{74,80},{100,92}},
          textColor=DynamicSelect({0,0,255}, color2),
          horizontalAlignment=TextAlignment.Left,
          textString=DynamicSelect("%maxY2", String(maxY2, significantDigits=4))),
        Text(
          extent={{74,-64},{100,-52}},
          textColor=DynamicSelect({0,0,255}, color2),
          horizontalAlignment=TextAlignment.Left,
          textString=DynamicSelect("%minY2", String(minY2, significantDigits=4))),
        Text(
          extent={{-72,-96},{-4,-84}},
          textColor=DynamicSelect({0,0,255}, color2),
          horizontalAlignment=TextAlignment.Left,
          textString=DynamicSelect("%minX2", String(minX2, significantDigits=4))),
        Text(
          extent={{4,-96},{72,-84}},
          textColor=DynamicSelect({0,0,255}, color2),
          horizontalAlignment=TextAlignment.Right,
          textString=DynamicSelect("%maxX2", String(maxX2, significantDigits=4)))}),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
    Documentation(info="<html>
<p>Shows two rows of points as curves in one frame, such as the temperatures on both sides of a heat exchanger. Each curve has its own axes, whose end values are written in the color of the curve: vertical ones on the left for curve 1 and on the right for curve 2, horizontal ones in the upper line for curve 1 and in the lower line for curve 2. No result of the model depends on it.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The axes do not follow the values. A point outside them is drawn outside the frame.</li>
<li>A single point gives no visible line.</li>
<li>The low end of an axis may be the larger value: the picture is then mirrored.</li>
<li>If both ends of an axis are equal, all points are drawn at its low end.</li>
<li>The ends of the axes are written with four digits: 273.15 appears as 273.1 or 273.2.</li>
<li>Before a run example curves are shown in the default colors; the values, <code>color1</code> and <code>color2</code> appear with a result.</li>
<li>The numbers have no unit. Convert them before, if they should be shown in another unit.</li>
</ul>
<h4>Use</h4>
<ul>
<li>The points and axes of curve 2 are those of curve 1 unless they are set. Compare the values at both sides of the frame before comparing the curves.</li>
<li>The curves may have different numbers of points. Then set both <code>x2</code> and <code>y2</code>.</li>
</ul>
</html>"));
end SpatialPlot2;
