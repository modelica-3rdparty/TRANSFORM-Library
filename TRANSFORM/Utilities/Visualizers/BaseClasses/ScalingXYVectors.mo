within TRANSFORM.Utilities.Visualizers.BaseClasses;
partial model ScalingXYVectors "Base model that scales a curve to the range 0 to 1"
  parameter Real minX=0 "Horizontal value at the left edge";
  parameter Real maxX=1 "Horizontal value at the right edge";
  parameter Real minY=0 "Vertical value at the lower edge";
  parameter Real maxY=1 "Vertical value at the upper edge";
  input Real scaledX[:] = {1} "Horizontal values of the curve";
  input Real scaledY[size(scaledX, 1)] "Vertical values of the curve";
  Real unScaledX[size(scaledX, 1)](each min=0, each max=1) "Horizontal values on the scale from 0 to 1";
  Real unScaledY[size(scaledX, 1)](each min=0, each max=1) "Vertical values on the scale from 0 to 1";
equation
  scaledX = unScaledX*(maxX - minX) + fill(minX, size(scaledX, 1));
  scaledY = unScaledY*(maxY - minY) + fill(minY, size(scaledY, 1));
  annotation (Documentation(info="<html>
<p>Base of displays of a curve. It gives the position of each point (<code>scaledX</code>, <code>scaledY</code>) in the frame as fractions: <code>unScaledX</code> is 0 at <code>minX</code> and 1 at <code>maxX</code>, <code>unScaledY</code> 0 at <code>minY</code> and 1 at <code>maxY</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The two ends of an axis must differ.</li>
<li>A point outside the frame has a fraction below 0 or above 1. A tool may report this, and the run goes on.</li>
</ul>
</html>"));
end ScalingXYVectors;
