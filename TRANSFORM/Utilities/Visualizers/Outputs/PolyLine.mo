within TRANSFORM.Utilities.Visualizers.Outputs;
model PolyLine "Curve through points, without axes"
  input Real x[:]={1} "Horizontal values of the curve" annotation (Dialog);
  input Real y[size(x, 1)]={1} "Vertical values of the curve" annotation (Dialog);

  parameter TRANSFORM.Utilities.Visualizers.BaseClasses.Color color={255,0,0} "Color of the curve" annotation (__Dymola_Hide=false);

  extends TRANSFORM.Utilities.Visualizers.BaseClasses.ScalingXYVectors(scaledX=x, scaledY=y);

  final Real[size(x, 1), 2] points=transpose({unScaledX,unScaledY}) "Points of the curve on the scale from 0 to 1"
    annotation (__Dymola_Hide=false);

  annotation (Icon(coordinateSystem(
        preserveAspectRatio=false,
        extent={{0,0},{1,1}},
        grid={0.01,0.01}), graphics={Line(
          points=DynamicSelect({{0,0},{0.4,0.7},{0.6,0.4},{1,1}}, points),
          color=color,
          pattern=LinePattern.Solid)}),
    Documentation(info="<html>
<p>Curve through points (<code>x[i]</code>, <code>y[i]</code>) at the present time, such as the temperatures along a pipe, without frame or numbers. It is the part of <a href=\"modelica://TRANSFORM.Utilities.Visualizers.Outputs.SpatialPlot\">SpatialPlot</a> that draws the curve. No result of the model depends on it.</p>
<h4>Use</h4>
<ul>
<li>The points are joined in their order.</li>
<li>A point outside the range is drawn outside the frame. A tool may also report it, and the run goes on.</li>
</ul>
</html>"));
end PolyLine;
