within TRANSFORM.Utilities.Visualizers.Outputs;
model SpatialPlot "Curve in a frame, such as a profile along a pipe"
  input Real x[:]={1} "Horizontal values of the points" annotation (Dialog);
  input Real y[size(x, 1)]={1} "Vertical values of the points" annotation (Dialog);
  parameter Real minX=0 "Value at the left edge";
  parameter Real maxX=1 "Value at the right edge";
  parameter Real minY=0 "Value at the lower edge";
  parameter Real maxY=1 "Value at the upper edge";
  parameter BaseClasses.Color color={255,0,0} "Color of the curve";
  PolyLine PolyLine1(
    x=x,
    y=y,
    minX=minX,
    maxX=maxX,
    minY=minY,
    maxY=maxY,
    color=color) "Curve" annotation (Placement(transformation(extent={{-66,-74},{92,92}})));
  // Public, because a tool may leave protected variables out of the result that moves the picture
  final Real curve[size(x, 1), 2]=[-66 .+ 158*PolyLine1.unScaledX, -74 .+ 166*PolyLine1.unScaledY] "Curve in the coordinates of the icon";
  annotation (
    defaultComponentName="spatialPlot",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{-66,-74},{92,92}},
          lineColor={0,0,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(
          points=DynamicSelect({{-66,-57},{-26,18},{13,51},{52,67},{92,76}}, curve),
          color=DynamicSelect({255,0,0}, color)),
        Text(
          extent={{-100,80},{-70,92}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Right,
          textString=DynamicSelect("%maxY", String(maxY, significantDigits=4))),
        Text(
          extent={{-100,-74},{-70,-62}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Right,
          textString=DynamicSelect("%minY", String(minY, significantDigits=4))),
        Text(
          extent={{-66,-90},{0,-78}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Left,
          textString=DynamicSelect("%minX", String(minX, significantDigits=4))),
        Text(
          extent={{26,-90},{92,-78}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Right,
          textString=DynamicSelect("%maxX", String(maxX, significantDigits=4)))}),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}})),
    Documentation(info="<html>
<p>Shows a row of points as a curve in a frame, with the values at the ends of the axes. The curve moves as the values change during a run. <code>SpatialPlot2</code> shows two curves. No result of the model depends on it.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The axes do not follow the values. A point outside them is drawn outside the frame.</li>
<li>A single point gives no visible line.</li>
<li>The low end of an axis may be the larger value: the picture is then mirrored.</li>
<li>If both ends of an axis are equal, all points are drawn at its low end.</li>
<li>The ends of the axes are written with four digits: 273.15 appears as 273.1 or 273.2.</li>
<li>Before a run an example curve is shown in the default color; the values and <code>color</code> appear with a result.</li>
<li>The numbers have no unit. Convert them before, if they should be shown in another unit.</li>
</ul>
</html>"));
end SpatialPlot;
