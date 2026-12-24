within TRANSFORM.Utilities.Visualizers.Outputs;
model SpatialPlot "Curve through points, with axes"
  input Real x[:]={1} "Horizontal values of the curve" annotation (Dialog);
  input Real y[size(x, 1)]={1} "Vertical values of the curve" annotation (Dialog);
  parameter Real minX=0 "Horizontal value at the left edge";
  parameter Real maxX=1 "Horizontal value at the right edge";
  parameter Real minY=0 "Vertical value at the lower edge";
  parameter Real maxY=1 "Vertical value at the upper edge";
  parameter TRANSFORM.Utilities.Visualizers.BaseClasses.Color color={255,0,0} "Color of the curve";

  TRANSFORM.Utilities.Visualizers.Outputs.PolyLine PolyLine1(
    x=x,
    y=y,
    minX=minX,
    maxX=maxX,
    minY=minY,
    maxY=maxY,
    color=color) "Curve" annotation (__Dymola_layer="icon", Placement(transformation(extent={{-80,-80},{80,80}}, rotation=0)));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}}), graphics={
        Rectangle(extent={{-80,80},{80,-80}}, lineColor={0,0,255}),
        Text(
          extent={{-100,76},{-74,84}},
          textColor={0,0,255},
          textString="%maxY"),
        Text(
          extent={{-100,-84},{-74,-76}},
          textColor={0,0,255},
          textString="%minY"),
        Text(
          extent={{-94,-94},{-64,-86}},
          textColor={0,0,255},
          textString="%minX"),
        Text(
          extent={{66,-94},{96,-86}},
          textColor={0,0,255},
          textString="%maxX")}),
    Documentation(info="<html>
<p>Curve through points (<code>x[i]</code>, <code>y[i]</code>) in a frame in the diagram, for example the temperatures over the length of a pipe. It shows the present time and changes during the run. No result of the model depends on it.</p>
<h4>Use</h4>
<ul>
<li>Set the four ends of the axes. They do not follow the values, and a point outside is drawn outside the frame.</li>
<li><a href=\"modelica://TRANSFORM.Utilities.Visualizers.Outputs.SpatialPlot2\">SpatialPlot2</a> shows two curves.</li>
</ul>
</html>"));
end SpatialPlot;
