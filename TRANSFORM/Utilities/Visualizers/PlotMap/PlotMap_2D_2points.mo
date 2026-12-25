within TRANSFORM.Utilities.Visualizers.PlotMap;
model PlotMap_2D_2points "Two dots on an image of a diagram"

  extends TRANSFORM.Utilities.Visualizers.PlotMap.PlotMap_2D;

  parameter Real x_scale_2[2]=x_scale "Values at the ends of the x-axis for the second dot" annotation(Dialog(tab="More Dots"));
  parameter Real y_scale_2[2]=y_scale "Values at the ends of the y-axis for the second dot" annotation(Dialog(tab="More Dots"));

  parameter Real dotSize_2=dotSize "Radius of the second dot, where the image is 100 wide" annotation(Dialog(tab="More Dots",group="Effects"));
  parameter Integer[3] dotColor_2=dotColor "Color of the second dot" annotation (choices(
      choice={0,0,0} "Black",
      choice={255,0,0} "Red",
      choice={255,230,0} "Yellow",
      choice={0,0,255} "Blue",
      choice={50,205,50} "Green",
      choice={255,255,255} "White"),Dialog(tab="More Dots",group="Effects"));

  input Real x_2=0 "Horizontal value of the second dot, in the unit of x_scale_2"
    annotation (Dialog(tab="More Dots",group="Inputs"));
  input Real y_2=0 "Vertical value of the second dot, in the unit of y_scale_2"
    annotation (Dialog(tab="More Dots",group="Inputs"));

  Real x_scaled_2 "x_2 as a fraction of the x-axis";
  Real y_scaled_2 "y_2 as a fraction of the y-axis";

  Real x_pixel_2 "Horizontal position of the second dot in the image";
  Real y_pixel_2 "Vertical position of the second dot in the image";

equation

  assert(x_scale_2[2] > x_scale_2[1], "x_scale_2[2] must be greater than x_scale_2[1]");
  assert(y_scale_2[2] > y_scale_2[1], "y_scale_2[2] must be greater than y_scale_2[1]");

// Normalize input to give values between 0 and 1 when within nominal range
  if log_scale[1] then
    x_scaled_2 = if x_scale_2[1] > 0 then
      log10(max(x_2, Modelica.Constants.eps*x_scale_2[1])/x_scale_2[1])/log10(x_scale_2[2]/x_scale_2[1])
      else (log10(x_2 + 1) - log10(x_scale_2[1] + 1))/(log10(x_scale_2[2] + 1) - log10(x_scale_2[1] + 1));
  else
    x_scaled_2 = (x_2 - x_scale_2[1])/(x_scale_2[2] - x_scale_2[1]);
  end if;

  if log_scale[2] then
    y_scaled_2 = (log10(y_2)  - log10(y_scale_2[1])) /(log10(y_scale_2[2])  -
      log10(y_scale_2[1]));
  else
    y_scaled_2 = (y_2 - y_scale_2[1])/(y_scale_2[2] - y_scale_2[1]);
  end if;

  // Map the normalized values to pixel space
  x_scaled_2 = (x_pixel_2 - lowerLeft[1])/(lowerRight[1] - lowerLeft[1]);
  y_scaled_2 = (y_pixel_2 - lowerLeft[2])/(upperLeft[2] - lowerLeft[2]);

  annotation (
    defaultComponentName="map",
    Icon(coordinateSystem(
        preserveAspectRatio=true,
        extent={{0,0},{100,100}},
        grid={1,1}), graphics={
        Ellipse(
          extent=DynamicSelect({{-dotSize_2,-dotSize_2},{dotSize_2,dotSize_2}}, {{
              x_pixel_2 - dotSize_2,y_pixel_2 - dotSize_2},{x_pixel_2 + dotSize_2,y_pixel_2 +
              dotSize_2}}),
          lineColor={0,0,0},
          fillColor=dotColor_2,
          fillPattern=FillPattern.Sphere)}),
    Diagram(coordinateSystem(extent={{0,0},{100,100}}, grid={1,1})),
    Documentation(info="<html>
<p>As <a href=\"modelica://TRANSFORM.Utilities.Visualizers.PlotMap.PlotMap_2D\">PlotMap_2D</a> with a second dot, for example the states at the inlet and at the outlet of a pipe.</p>
<h4>Use</h4>
<ul>
<li>The second dot can have its own axes, <code>x_scale_2</code> and <code>y_scale_2</code>, on the same place in the image. <code>log_scale</code> holds for both dots.</li>
</ul>
</html>"));
end PlotMap_2D_2points;
