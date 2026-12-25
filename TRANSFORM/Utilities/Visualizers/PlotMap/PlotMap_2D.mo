within TRANSFORM.Utilities.Visualizers.PlotMap;
model PlotMap_2D "Dot on an image of a diagram"

  parameter String imageName="" "Image file of the diagram" annotation (Dialog(
        loadSelector(filter="All files (*.*);;PNG files (*.png)", caption="Open image file")));
  parameter Real dotSize=1 "Radius of the dot, where the image is 100 wide" annotation (Dialog(group="Effects"));
  parameter Integer[3] dotColor={50,205,50} "Dot color" annotation (choices(
      choice={0,0,0} "Black",
      choice={255,0,0} "Red",
      choice={255,230,0} "Yellow",
      choice={0,0,255} "Blue",
      choice={50,205,50} "Green",
      choice={255,255,255} "White"), Dialog(group="Effects"));
  parameter Real x_scale[2]={0,1} "Values at the left and right end of the x-axis";
  parameter Real y_scale[2]={0,1} "Values at the lower and upper end of the y-axis";

  input Real x=0 "Horizontal value of the dot, in the unit of x_scale"
    annotation (Dialog(group="Inputs"));
  input Real y=0 "Vertical value of the dot, in the unit of y_scale"
    annotation (Dialog(group="Inputs"));

  parameter Boolean showAnchors=true "= true to show a dot at each corner of the axes"
    annotation (Dialog(tab="Anchor Coordinates {x,y}"));
  parameter Real anchorSize=1 "Radius of the corner dots"
    annotation (Dialog(tab="Anchor Coordinates {x,y}"));
  parameter Real lowerLeft[2]={0,0} "Position of the lower left corner of the axes in the image"
    annotation (Dialog(tab="Anchor Coordinates {x,y}"));
  parameter Real upperRight[2]={100,100} "Position of the upper right corner of the axes in the image"
    annotation (Dialog(tab="Anchor Coordinates {x,y}"));
  parameter Real upperLeft[2]={lowerLeft[1],upperRight[2]} "Position of the upper left corner of the axes in the image"
    annotation (Dialog(tab="Anchor Coordinates {x,y}"));
  parameter Real lowerRight[2]={upperRight[1],lowerLeft[2]} "Position of the lower right corner of the axes in the image"
    annotation (Dialog(tab="Anchor Coordinates {x,y}"));

  Real x_scaled "x as a fraction of the x-axis";
  Real y_scaled "y as a fraction of the y-axis";

  Real x_pixel "Horizontal position of the dot in the image";
  Real y_pixel "Vertical position of the dot in the image";

  parameter Boolean log_scale[2]={false,false}
    "= true for a logarithmic axis, {x-axis, y-axis}";
equation

  assert(x_scale[2] > x_scale[1], "x_scale[2] must be greater than x_scale[1]");
  assert(y_scale[2] > y_scale[1], "y_scale[2] must be greater than y_scale[1]");

// Normalize input to give values between 0 and 1 when within nominal range
  if log_scale[1] then
    // An axis from 0 or below has no logarithm at its start: log10(x + 1) then. The limit on x only
    // keeps a value of 0 off the left end of the image.
    x_scaled = if x_scale[1] > 0 then
      log10(max(x, Modelica.Constants.eps*x_scale[1])/x_scale[1])/log10(x_scale[2]/x_scale[1])
      else (log10(x + 1) - log10(x_scale[1] + 1))/(log10(x_scale[2] + 1) - log10(x_scale[1] + 1));
  else
    x_scaled = (x - x_scale[1])/(x_scale[2] - x_scale[1]);
  end if;

  if log_scale[2] then
    y_scaled = (log10(y)  - log10(y_scale[1])) /(log10(y_scale[2])  -
      log10(y_scale[1]));
  else
    y_scaled = (y - y_scale[1])/(y_scale[2] - y_scale[1]);
  end if;

  // Map the normalized values to pixel space
  x_scaled = (x_pixel - lowerLeft[1])/(lowerRight[1] - lowerLeft[1]);
  y_scaled = (y_pixel - lowerLeft[2])/(upperLeft[2] - lowerLeft[2]);

  annotation (
    defaultComponentName="map",
    Icon(coordinateSystem(
        preserveAspectRatio=true,
        extent={{0,0},{100,100}},
        grid={1,1}), graphics={
        Bitmap(extent={{0,0},{100,100}}, fileName=imageName),
        Ellipse(
          extent=DynamicSelect({{-anchorSize,-anchorSize},{anchorSize,
              anchorSize}}, {{lowerLeft[1] - anchorSize,lowerLeft[2] -
              anchorSize},{lowerLeft[1] + anchorSize,lowerLeft[2] + anchorSize}}),
          lineColor={0,0,0},
          fillColor={255,255,0},
          fillPattern=FillPattern.Sphere,
          visible=showAnchors),
        Ellipse(
          extent=DynamicSelect({{-anchorSize,-anchorSize},{anchorSize,
              anchorSize}}, {{lowerRight[1] - anchorSize,lowerRight[2] -
              anchorSize},{lowerRight[1] + anchorSize,lowerRight[2] +
              anchorSize}}),
          lineColor={0,0,0},
          fillColor={255,255,0},
          fillPattern=FillPattern.Sphere,
          visible=showAnchors),
        Ellipse(
          extent=DynamicSelect({{-anchorSize,-anchorSize},{anchorSize,
              anchorSize}}, {{upperLeft[1] - anchorSize,upperLeft[2] -
              anchorSize},{upperLeft[1] + anchorSize,upperLeft[2] + anchorSize}}),
          lineColor={0,0,0},
          fillColor={255,255,0},
          fillPattern=FillPattern.Sphere,
          visible=showAnchors),
        Ellipse(
          extent=DynamicSelect({{-anchorSize,-anchorSize},{anchorSize,
              anchorSize}}, {{upperRight[1] - anchorSize,upperRight[2] -
              anchorSize},{upperRight[1] + anchorSize,upperRight[2] +
              anchorSize}}),
          lineColor={0,0,0},
          fillColor={255,255,0},
          fillPattern=FillPattern.Sphere,
          visible=showAnchors),
        Ellipse(
          extent=DynamicSelect({{-dotSize,-dotSize},{dotSize,dotSize}}, {{
              x_pixel - dotSize,y_pixel - dotSize},{x_pixel + dotSize,y_pixel +
              dotSize}}),
          lineColor={0,0,0},
          fillColor=dotColor,
          fillPattern=FillPattern.Sphere)}),
    Diagram(coordinateSystem(extent={{0,0},{100,100}}, grid={1,1})),
    Documentation(info="<html>
<p>Shows the point <code>x</code>, <code>y</code> as a dot on an image of a diagram, such as a map of flow regimes.</p>
<ul>
<li><code>lowerLeft</code> and <code>upperRight</code> give the corners of the diagram inside the image, on a scale from 0 to 100 over the whole image in both directions. Set them so that the yellow anchor dots lie on the corners of the axes.</li>
<li><code>x_scale</code> and <code>y_scale</code> are the values of the axes at these corners.</li>
<li>A logarithmic x-axis that starts at 0 is drawn as <code>log10(x + 1)</code>, which is close to a logarithmic axis only for values far above 1. A logarithmic y-axis must start above 0.</li>
</ul>
</html>"));
end PlotMap_2D;
