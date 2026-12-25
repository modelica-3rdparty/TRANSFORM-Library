within TRANSFORM.Utilities.Visualizers.BaseClasses;
partial model ScalingXYVectors "Base for a display of a row of points on two axes"
  parameter Real minX=0 "Value at the left end of the horizontal axis";
  parameter Real maxX=1 "Value at the right end of the horizontal axis";
  parameter Real minY=0 "Value at the lower end of the vertical axis";
  parameter Real maxY=1 "Value at the upper end of the vertical axis";
  input Real scaledX[:]={1} "Horizontal values, in the user's scale";
  input Real scaledY[size(scaledX, 1)] "Vertical values, in the user's scale";
  Real unScaledX[size(scaledX, 1)] "Places on the horizontal axis: 0 at minX, 1 at maxX, not limited";
  Real unScaledY[size(scaledX, 1)] "Places on the vertical axis: 0 at minY, 1 at maxY, not limited";
protected
  // Decided from parameters only: a display must neither stop a run nor make an event
  final parameter Real perUnitX=if abs(maxX - minX) > 0 then 1/(maxX - minX) else 0
    "Change of the horizontal place per unit, zero for an axis without length";
  final parameter Real perUnitY=if abs(maxY - minY) > 0 then 1/(maxY - minY) else 0
    "Change of the vertical place per unit, zero for an axis without length";
equation
  for i in 1:size(scaledX, 1) loop
    unScaledX[i] = (scaledX[i] - minX)*perUnitX;
    unScaledY[i] = (scaledY[i] - minY)*perUnitY;
  end for;
  annotation (Documentation(info="<html>
<p>Base for a display of points in a plane. It computes the place of each point on two linear axes.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>A point outside an axis gives a place below 0 or above 1.</li>
<li>The low end of an axis may be the larger value; the axis is then reversed.</li>
<li>If both ends of an axis are equal, every point is at its place 0.</li>
</ul>
</html>"));
end ScalingXYVectors;
