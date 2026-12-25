within TRANSFORM.Math;
function cspline "Cubic spline through points with given slopes, with lines outside"
  extends TRANSFORM.Icons.Function;
  input Real x0 "Abscissa value of interest";
  input Real x[:] "Abscissa array";
  input Real y[size(x,1)] "Ordinate array";
  input Real d[size(x,1)] "Slopes at the data points, for example from splineDerivatives";
  output Real result "Interpolated ordinate value";
protected
    Integer i "Integer to select data interval";
algorithm
  i := 1;
  for j in 1:size(x, 1) - 1 loop
    if x0 > x[j] then
      i := j;
    end if;
  end for;
  // Extrapolate or interpolate the data
  result := TRANSFORM.Math.cubicHermiteSplineLinearExtrapolation(
    x=x0,
    x1=x[i],
    x2=x[i + 1],
    y1=y[i],
    y2=y[i + 1],
    y1d=d[i],
    y2d=d[i + 1]);
  annotation(smoothOrder=3, Documentation(info="<html>
<p>Smooth curve through any number of points with given slopes: a cubic between two neighboring points, a straight line outside the first and the last one.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>At least two points, with <code>x</code> strictly increasing. This is not checked, and decreasing values give a wrong result.</li>
<li><a href=\"modelica://TRANSFORM.Math.splineDerivatives\">splineDerivatives</a> calculates slopes <code>d</code> from the points. Calculate them once, as a parameter.</li>
<li>The slope is continuous, the curvature is not.</li>
</ul>
</html>"));
end cspline;
