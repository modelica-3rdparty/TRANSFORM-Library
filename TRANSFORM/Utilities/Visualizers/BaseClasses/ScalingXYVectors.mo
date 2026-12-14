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
end ScalingXYVectors;
