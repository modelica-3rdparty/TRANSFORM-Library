within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.FourQuadrant;
package Functions "Functions of Pump_FourQuadrant: the user's rated-speed curve in the Suter form"
  extends Modelica.Icons.FunctionsPackage;

  function arcValue
    "Suter value y(v)*cos(theta - pi)^2 on the user's arc at rated speed (alpha = 1, v = tan(theta - pi)), y a cubic Hermite spline in v"
    extends TRANSFORM.Icons.Function;
    input Real theta "Suter angle, in (pi/2, 3*pi/2)";
    input Real v_pts[:] "Relative flows of the user curve, strictly increasing (below 0: reverse flow)";
    input Real y_pts[size(v_pts, 1)] "Relative head (or torque) at v_pts, rated speed";
    input Real d_pts[size(v_pts, 1)] "Spline slopes dy/dv at v_pts";
    output Real y "y(v)/(1 + v^2)";
  protected
    Real c = cos(theta - Modelica.Constants.pi);
    Real v = tan(theta - Modelica.Constants.pi);
    Integer n = size(v_pts, 1);
    Integer i;
  algorithm
    i := 1;
    for j in 1:n - 1 loop
      if v > v_pts[j] then
        i := j;
      end if;
    end for;
    y := TRANSFORM.Math.cubicHermiteSplineLinearExtrapolation(
      x=v, x1=v_pts[i], x2=v_pts[i + 1], y1=y_pts[i], y2=y_pts[i + 1],
      y1d=d_pts[i], y2d=d_pts[i + 1])*c^2;
    annotation (smoothOrder=1, Documentation(info="<html>
<p>A value of the user's curve at rated speed, written in the Suter form. On that curve the relative
speed is alpha = 1 and the relative flow is v = tan(theta - pi), so alpha^2 + v^2 = 1/cos(theta - pi)^2
and the Suter value is y(v)/(1 + v^2) = y(v)*cos(theta - pi)^2.</p>
<p>Inputs: the angle <code>theta</code>; the curve's relative flows <code>v_pts</code>, strictly
increasing; its values <code>y_pts</code> (relative head or relative torque) and the spline slopes
<code>d_pts</code> at those flows (for example from <code>TRANSFORM.Math.splineDerivatives</code> or
<code>shapeSlopes</code>).</p>
<p>Output: <code>y</code> = y(v)*cos(theta - pi)^2.</p>
<p>Method: y(v) is the cubic Hermite spline through the points with the given slopes
(<code>TRANSFORM.Math.cubicHermiteSplineLinearExtrapolation</code>), continued along its end tangent
outside the points. The function is continuous with its first derivative in theta.</p>
</html>"));
  end arcValue;

  function shapeSlopes
    "Slopes for a shape-preserving C1 cubic Hermite spline: 0 at a local extremum, Fritsch-Carlson limited elsewhere, so between two points the spline stays between their values"
    extends TRANSFORM.Icons.Function;
    input Real x[:] "Support points, strictly increasing";
    input Real y[size(x, 1)] "Values at x";
    output Real d[size(x, 1)] "Slopes dy/dx at x";
  protected
    Integer n = size(x, 1);
    Real delta[max(n - 1, 1)] "Secant slopes";
    Real a;
    Real b;
    Real t;
  algorithm
    if n == 1 then
      d[1] := 0;
    else
      for i in 1:n - 1 loop
        delta[i] := (y[i + 1] - y[i])/(x[i + 1] - x[i]);
      end for;
      d[1] := delta[1];
      d[n] := delta[n - 1];
      for i in 2:n - 1 loop
        // A sign change of the secant is a local extremum: flat there, no overshoot
        d[i] := if delta[i - 1]*delta[i] > 0 then (delta[i - 1] + delta[i])/2 else 0;
      end for;
      // Fritsch and Carlson (1980): each segment monotone between its end values
      for i in 1:n - 1 loop
        if abs(delta[i]) < Modelica.Constants.small then
          d[i] := 0;
          d[i + 1] := 0;
        else
          a := d[i]/delta[i];
          b := d[i + 1]/delta[i];
          if a^2 + b^2 > 9 then
            t := 3/sqrt(a^2 + b^2);
            d[i] := t*a*delta[i];
            d[i + 1] := t*b*delta[i];
          end if;
        end if;
      end for;
    end if;
    annotation (Documentation(info="<html>
<p>Slopes at the support points of a cubic Hermite spline that keeps the shape of the data: between
two neighbouring points the spline stays between their values, so it adds no extremum of its own.
Used for the efficiency curve, where an overshoot would give an efficiency above or below every
point given.</p>
<p>Inputs: the support points <code>x</code>, strictly increasing, and the values <code>y</code>.</p>
<p>Output: the slopes <code>d</code> = dy/dx at <code>x</code>.</p>
<p>Method: the end slopes are the end secants. At an interior point the slope is the mean of the two
neighbouring secants, or 0 where the secants differ in sign (a local extremum of the data). Each
segment is then limited as by Fritsch and Carlson (1980): where the slopes over the secant,
a and b, have a^2 + b^2 &gt; 9, both are scaled by 3/sqrt(a^2 + b^2); a flat segment gets zero
slopes at both ends. With one point the slope is 0.</p>
<p>Reference: F. N. Fritsch and R. E. Carlson, Monotone piecewise cubic interpolation,
SIAM Journal on Numerical Analysis 17 (1980) 238-246.</p>
</html>"));
  end shapeSlopes;

  function splineValue
    "Cubic Hermite spline through (x_pts, y_pts) with slopes d_pts, linear beyond the end points"
    extends TRANSFORM.Icons.Function;
    input Real x "Where the spline is evaluated";
    input Real x_pts[:] "Support points, strictly increasing";
    input Real y_pts[size(x_pts, 1)] "Values at x_pts";
    input Real d_pts[size(x_pts, 1)] "Slopes dy/dx at x_pts";
    output Real y "Spline value at x";
  protected
    Integer n = size(x_pts, 1);
    Integer i;
  algorithm
    i := 1;
    for j in 1:n - 1 loop
      if x > x_pts[j] then
        i := j;
      end if;
    end for;
    y := TRANSFORM.Math.cubicHermiteSplineLinearExtrapolation(
      x=x, x1=x_pts[i], x2=x_pts[i + 1], y1=y_pts[i], y2=y_pts[i + 1],
      y1d=d_pts[i], y2d=d_pts[i + 1]);
    annotation (smoothOrder=1, Documentation(info="<html>
<p>Value of the cubic Hermite spline through the points (<code>x_pts</code>, <code>y_pts</code>)
with the slopes <code>d_pts</code>.</p>
<p>Inputs: <code>x</code>; the support points <code>x_pts</code>, strictly increasing, at least two;
the values <code>y_pts</code> and slopes <code>d_pts</code> there.</p>
<p>Output: <code>y</code>, the spline at <code>x</code>.</p>
<p>Method: the segment holding <code>x</code> is found and evaluated with
<code>TRANSFORM.Math.cubicHermiteSplineLinearExtrapolation</code>; before the first point and after
the last the spline continues along the end tangent.</p>
</html>"));
  end splineValue;

  function splineSlope "Slope dy/dx of splineValue"
    extends TRANSFORM.Icons.Function;
    input Real x "Where the slope is evaluated";
    input Real x_pts[:] "Support points, strictly increasing";
    input Real y_pts[size(x_pts, 1)] "Values at x_pts";
    input Real d_pts[size(x_pts, 1)] "Slopes dy/dx at x_pts";
    output Real dy "Slope dy/dx of the spline at x";
  protected
    Integer n = size(x_pts, 1);
    Integer i;
    Real h;
    Real t;
  algorithm
    i := 1;
    for j in 1:n - 1 loop
      if x > x_pts[j] then
        i := j;
      end if;
    end for;
    if x <= x_pts[1] then
      dy := d_pts[1];
    elseif x >= x_pts[n] then
      dy := d_pts[n];
    else
      h := x_pts[i + 1] - x_pts[i];
      t := (x - x_pts[i])/h;
      dy := (6*t^2 - 6*t)*(y_pts[i] - y_pts[i + 1])/h + (3*t^2 - 4*t + 1)*d_pts[i] + (3*t^2
         - 2*t)*d_pts[i + 1];
    end if;
    annotation (Documentation(info="<html>
<p>Slope of the spline of <code>splineValue</code> with the same inputs.</p>
<p>Inputs: as <code>splineValue</code>.</p>
<p>Output: <code>dy</code> = dy/dx at <code>x</code>.</p>
<p>Method: the derivative of the cubic Hermite segment holding <code>x</code>, with t = (x -
x_i)/h and h the segment length; before the first point and after the last, the end slope.</p>
</html>"));
  end splineSlope;

  function maxSlopeReverse
    "Largest slope dy/dx of splineValue over the reverse-flow part of the curve, x_pts[1] <= x <= min(0, x_pts[n]); -1 if the curve has no point below 0"
    extends TRANSFORM.Icons.Function;
    input Real x_pts[:] "Support points, strictly increasing";
    input Real y_pts[size(x_pts, 1)] "Values at x_pts";
    input Real d_pts[size(x_pts, 1)] "Slopes dy/dx at x_pts";
    output Real dy_max "Largest slope dy/dx for x_pts[1] <= x <= min(0, x_pts[n]); -1 if x_pts[1] >= 0";
  protected
    Integer n = size(x_pts, 1);
    Real h "Segment length";
    Real s "Secant slope";
    Real t_hi "End of the segment's part with x <= 0, as a fraction of the segment";
    Real a "Coefficients of the slope dy/dx = a*t^2 + b*t + d1 along a segment";
    Real b;
    Real t_s "Where the slope is extreme (the spline's inflection point)";
  algorithm
    dy_max := -1;
    if x_pts[1] < 0 then
      dy_max := d_pts[1];
      for i in 1:n - 1 loop
        if x_pts[i] < 0 then
          // On a segment the slope is a quadratic in t = (x - x_i)/h, so its largest value lies at
          // an end of the checked part or at the quadratic's vertex
          h := x_pts[i + 1] - x_pts[i];
          s := (y_pts[i + 1] - y_pts[i])/h;
          t_hi := min(1, -x_pts[i]/h);
          a := 3*d_pts[i] + 3*d_pts[i + 1] - 6*s;
          b := 6*s - 4*d_pts[i] - 2*d_pts[i + 1];
          dy_max := max(dy_max, a*t_hi^2 + b*t_hi + d_pts[i]);
          if abs(a) > Modelica.Constants.small then
            t_s := -b/(2*a);
            if t_s > 0 and t_s < t_hi then
              dy_max := max(dy_max, a*t_s^2 + b*t_s + d_pts[i]);
            end if;
          end if;
        end if;
      end for;
    end if;
    annotation (Documentation(info="<html>
<p>Largest slope of the spline of <code>splineValue</code> over the part of the curve below zero flow,
from the first point to x = 0 (or to the last point, if that is below 0). <code>Pump_FourQuadrant</code>
uses it to check that the head does not fall as the reverse flow grows: a head curve with a positive
slope there acts as a negative resistance.</p>
<p>Inputs: as <code>splineValue</code>, without <code>x</code>.</p>
<p>Output: <code>dy_max</code>, the largest slope over that part; -1 if the first point is at x &ge; 0
(no reverse-flow part).</p>
<p>Method: on a segment the slope is a quadratic in t = (x - x_i)/h, so its largest value over the
checked part [0, t_hi] lies at t = 0 (the point's slope), at t_hi, or at the vertex of the quadratic
(the spline's inflection point) where that lies inside. The check is exact on the spline, not only
at the points.</p>
</html>"));
  end maxSlopeReverse;

  function arcTorque
    "Suter torque beta(v)*cos(theta - pi)^2 on the normal-pumping arc from head and efficiency data: beta = eta_nominal*h(v)*v/eta(v); with a curve from zero flow, below v_b a cubic from the shut-off torque"
    extends TRANSFORM.Icons.Function;
    input Real theta "Suter angle, in [pi, 3*pi/2)";
    input Real v_pts[:] "Relative flows of the user curve, increasing, >= 0";
    input Real h_pts[size(v_pts, 1)] "Relative head at v_pts";
    input Real dh_pts[size(v_pts, 1)] "Head spline slopes";
    input Real eta_pts[size(v_pts, 1)] "Efficiency at v_pts";
    input Real deta_pts[size(v_pts, 1)] "Efficiency spline slopes (shapeSlopes)";
    input Real eta_nominal "Efficiency at the rated point (tau_nominal's)";
    input Boolean shutOffBand "= true: the curve starts at zero flow; below v_b the cubic";
    input Real v_b "End of the shut-off band (relative flow, > 0)";
    input Real beta_0 "Relative torque at zero flow (the reference set's)";
    input Real dbeta_0 "Its slope d(beta)/dv (the reference set's)";
    input Real beta_b "Efficiency-data torque at v_b";
    input Real dbeta_b "Its slope at v_b";
    output Real y "beta(v)/(1 + v^2)";
  protected
    Real c = cos(theta - Modelica.Constants.pi);
    Real v = tan(theta - Modelica.Constants.pi);
    Real beta;
  algorithm
    if shutOffBand and v < v_b then
      // No division here: efficiency data say nothing about the torque at zero flow (0/0 or 0)
      beta := TRANSFORM.Math.cubicHermiteSplineLinearExtrapolation(
        x=v, x1=0, x2=v_b, y1=beta_0, y2=beta_b, y1d=dbeta_0, y2d=dbeta_b);
    else
      // Shaft power = hydraulic power/efficiency; eta > 0 here (v >= v_b > 0; or no band and
      // eta_pts > 0 wherever this branch is reached, and the spline stays between the points)
      beta := eta_nominal*splineValue(v, v_pts, h_pts, dh_pts)*v/splineValue(v, v_pts,
        eta_pts, deta_pts);
    end if;
    y := beta*c^2;
    annotation (smoothOrder=1, Documentation(info="<html>
<p>The relative hydraulic torque on the user's rated-speed curve when the curve gives efficiency (not
shaft power), in the Suter form as <code>arcValue</code>.</p>
<p>Inputs: the angle <code>theta</code>; the curve's relative flows <code>v_pts</code> (&ge; 0),
relative heads <code>h_pts</code> with slopes <code>dh_pts</code>, efficiencies <code>eta_pts</code>
with slopes <code>deta_pts</code> (from <code>shapeSlopes</code>); <code>eta_nominal</code>, which
sets the rated torque; and the shut-off band: <code>shutOffBand</code>, its end <code>v_b</code>, the
torque <code>beta_0</code> and slope <code>dbeta_0</code> at zero flow, and the torque
<code>beta_b</code> and slope <code>dbeta_b</code> at <code>v_b</code>.</p>
<p>Output: <code>y</code> = beta(v)*cos(theta - pi)^2.</p>
<p>Method: the shaft power is the hydraulic power over the efficiency, so beta(v) = eta_nominal*h(v)*v/eta(v),
with h and eta splines through the points. Efficiency data say nothing about the torque at zero flow,
so with <code>shutOffBand</code> the torque below <code>v_b</code> is the cubic Hermite polynomial that
matches value and slope at zero flow and at <code>v_b</code>; no division is made there.</p>
</html>"));
  end arcTorque;

  function specificSpeedUS
    "Specific speed in US units: N[rpm]*sqrt(Q[gpm])/H[ft]^0.75"
    extends TRANSFORM.Icons.Function;
    input SI.AngularVelocity omega "Speed";
    input SI.VolumeFlowRate V_flow "Volume flow rate";
    input SI.Height head "Head";
    output Real Ns "Specific speed, US units (rpm, gpm, ft)";
  algorithm
    Ns := Modelica.Units.Conversions.to_rpm(omega)*sqrt(
      TRANSFORM.Units.Conversions.Functions.VolumeFlowRate_m3_s.to_gpm(V_flow))/
      TRANSFORM.Units.Conversions.Functions.Distance_m.to_ft(head)^0.75;
    annotation (Documentation(info="<html>
<p>The pump specific speed in US customary units, Ns = N*sqrt(Q)/H^0.75 with N in rpm, Q in US gallons
per minute and H in feet, the units in which the reference sets of Wylie and Streeter are labelled.</p>
<p>Inputs: the speed <code>omega</code>, the volume flow rate <code>V_flow</code> and the head
<code>head</code>, all at the best-efficiency (rated) point.</p>
<p>Output: <code>Ns</code>.</p>
<p>Method: unit conversion with <code>Modelica.Units.Conversions.to_rpm</code> and
<code>TRANSFORM.Units.Conversions.Functions</code> (<code>to_gpm</code>, <code>to_ft</code>).</p>
</html>"));
  end specificSpeedUS;

  annotation (Documentation(info="<html>
<p>Functions that put the user's rated-speed curve of <code>Pump_FourQuadrant</code> into the Suter
form and check it at parameter time.</p>
</html>"));
end Functions;
