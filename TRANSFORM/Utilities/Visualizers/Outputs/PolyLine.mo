within TRANSFORM.Utilities.Visualizers.Outputs;
model PolyLine "Curve through a row of points"
  extends BaseClasses.ScalingXYVectors(final scaledX=x, final scaledY=y);
  input Real x[:]={1} "Horizontal values of the points" annotation (Dialog);
  input Real y[size(x, 1)]={1} "Vertical values of the points" annotation (Dialog);
  parameter BaseClasses.Color color={255,0,0} "Color of the curve";
  final Real points[size(x, 1), 2]=[unScaledX, unScaledY] "Places of the points on the axes: horizontal, vertical";
  annotation (
    defaultComponentName="polyLine",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{0,0},{1,1}}), graphics={Line(
          points=DynamicSelect({{0,0.1},{0.25,0.55},{0.5,0.75},{0.75,0.85},{1,0.9}}, points),
          color=DynamicSelect({255,0,0}, color))}),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{0,0},{1,1}})),
    Documentation(info="<html>
<p>Draws straight lines from point to point, in the order in which they are given, over the whole area of the icon. <code>SpatialPlot</code> adds a frame and the ends of the axes. No result of the model depends on it.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>A point outside the axes is drawn outside the icon.</li>
<li>A single point gives no visible line.</li>
<li>The low end of an axis may be the larger value: the picture is then mirrored.</li>
<li>If both ends of an axis are equal, all points are drawn at its low end.</li>
<li>Before a run an example curve is shown in the default color; the values and <code>color</code> appear with a result.</li>
</ul>
</html>"));
end PolyLine;
