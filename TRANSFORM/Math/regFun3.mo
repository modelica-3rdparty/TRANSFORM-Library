within TRANSFORM.Math;
function regFun3 "Co-monotonic and C1 smooth regularization function"
  extends TRANSFORM.Icons.Function;
  input Real x "Abscissa value";
  input Real x1 "Lower abscissa value";
  input Real x2 "Upper abscissa value";
  input Real y1 "Ordinate value at lower abscissa value";
  input Real y2 "Ordinate value at upper abscissa value";
  input Real y1d "Derivative at lower abscissa value";
  input Real y2d "Derivative at upper abscissa value";
  output Real y "Ordinate value";
  output Real c
    "Slope of linear section between two cubic polynomials or dummy linear section slope if single cubic is used";
protected
  Real h0 "Width of interval i=0";
  Real Delta0 "Slope of secant on interval i=0";
  Real xstar "Inflection point of cubic polynomial S0";
  Real mu "Distance of inflection point and left limit x0";
  Real eta "Distance of right limit x1 and inflection point";
  Real omega "Slope of cubic polynomial S0 at inflection point";
  Real rho "Weighting factor of eta and eta_tilde, mu and mu_tilde";
  Real theta0 "Slope metric";
  Real mu_tilde "Distance of start of linear section and left limit x0";
  Real eta_tilde "Distance of right limit x1 and end of linear section";
  Real xi1 "Start of linear section";
  Real xi2 "End of linear section";
  Real a1 "Leading coefficient of cubic on the left";
  Real a2 "Leading coefficient of cubic on the right";
  Real const12 "Integration constant of left cubic, linear section";
  Real const3 "Integration constant of right cubic";
  Real aux01;
  Real aux02;
algorithm
  // Check arguments: Data point position
  assert(x1 <x2,  "regFun3(): Data points not sorted appropriately (x0 = " +
    String(x1) + " > x1 = " + String(x2) + "). Please flip arguments.");
  // Check arguments: Data point derivatives
  if y1d*y2d >= 0 then
    // Derivatives at data points allow co-monotone interpolation, nothing to do
  else
    // Strictly speaking, derivatives at data points do not allow co-monotone interpolation, however, they may be numerically zero so assert this
    assert(abs(y1d)<Modelica.Constants.eps or abs(y2d)<Modelica.Constants.eps, "regFun3(): Derivatives at data points do not allow co-monotone interpolation, as both are non-zero, of opposite sign and have an absolute value larger than machine eps (y0d = " +
    String(y1d) + ", y1d = " + String(y2d) + "). Please correct arguments.");
  end if;
  h0 :=x2  -x1;
  Delta0 := (y2 -y1) /h0;
  if abs(Delta0) <= 0 then
    // Points (x0,y0) and (x1,y1) on horizontal line
    // Degenerate case as we cannot fulfill the C1 goal an comonotone behaviour at the same time
    y :=y1  + Delta0*(x-x1);     // y == y0 == y1 with additional term to assist automatic differentiation
    c := 0;
  elseif abs(y2d +y1d  - 2*Delta0) < 100*Modelica.Constants.eps then
    // Inflection point at +/- infinity, thus S0 is co-monotone and can be returned directly
    y :=y1  + (x-x1)*(y1d + (x-x1)/h0*( (-2*y1d-y2d+3*Delta0) + (x-x1)*(y1d+y2d-2*Delta0)/h0));
    // Provide a "dummy linear section slope" as the slope of the cubic at x:=(x0+x1)/2
    aux01 := (x1 +x2) /2;
    c := 3*(y1d +y2d  - 2*Delta0)*(aux01 -x1) ^2/h0^2 + 2*(-2*y1d -y2d  + 3*Delta0)*(aux01 -x1) /h0
       +y1d;
  else
    // Points (x0,y0) and (x1,y1) not on horizontal line and inflection point of S0 not at +/- infinity
    // Do actual interpolation
    xstar := 1/3*(-3*x1*y1d - 3*x1*y2d + 6*x1*Delta0 - 2*h0*y1d - h0*y2d + 3*h0*
      Delta0)/(-y1d -y2d  + 2*Delta0);
    mu := xstar -x1;
    eta :=x2  - xstar;
    omega := 3*(y1d +y2d  - 2*Delta0)*(xstar -x1) ^2/h0^2 + 2*(-2*y1d -y2d  + 3*
      Delta0)*(xstar -x1) /h0 +y1d;
    aux01 := 0.25*sign(Delta0)*min(abs(omega), abs(Delta0))
      "Slope c if not using plain cubic S0";
    if abs(y1d -y2d)  <= 100*Modelica.Constants.eps then
      // Equal slopes: the limit of the expression below, in which 2*(y1d - Delta0) cancels
      aux02 := (3*Delta0 - y1d)/2;
    elseif abs(y2d +y1d  - 2*Delta0) < 100*Modelica.Constants.eps then
      // (y1d+y0d-2*Delta0) approximately 0 -> avoid division by 0
      aux02 := (6*Delta0*(y2d +y1d  - 3/2*Delta0) -y2d *y1d -y2d ^2 -y1d ^2)*(
        if (y2d +y1d  - 2*Delta0) >= 0 then 1 else -1)*Modelica.Constants.inf;
    else
      // Okay, no guarding necessary
      aux02 := (6*Delta0*(y2d +y1d  - 3/2*Delta0) -y2d *y1d -y2d ^2 -y1d ^2)/(3*
        (y2d +y1d  - 2*Delta0));
    end if;
    //aux02 := -1/3*(y0d^2+y0d*y1d-6*y0d*Delta0+y1d^2-6*y1d*Delta0+9*Delta0^2)/(y0d+y1d-2*Delta0);
    //aux02 := -1/3*(6*y1d*y0*x1+y0d*y1d*x1^2-6*y0d*x0*y0+y0d^2*x0^2+y0d^2*x1^2+y1d^2*x1^2+y1d^2*x0^2-2*y0d*x0*y1d*x1-2*x0*y0d^2*x1+y0d*y1d*x0^2+6*y0d*x0*y1-6*y0d*y1*x1+6*y0d*y0*x1-2*x0*y1d^2*x1-6*y1d*y1*x1+6*y1d*x0*y1-6*y1d*x0*y0-18*y1*y0+9*y1^2+9*y0^2)/(y0d*x1^2-2*x0*y0d*x1+y1d*x1^2-2*x0*y1d*x1-2*y1*x1+2*y0*x1+y0d*x0^2+y1d*x0^2+2*x0*y1-2*x0*y0);
    // Test criteria (also used to avoid saddle points that lead to integrator contraction):
    //
    //  1. Cubic is not monotonic (from Gasparo Morandi)
    //       (Delta0*omega <= 0)
    //
    //  2. Cubic may be monotonic but the linear section slope c is either too close
    //     to zero or the end point of the linear section is left of the start point
    //     Note however, that the suggested slope has to have the same sign as Delta0.
    //       (abs(aux01)<abs(aux02) and aux02*Delta0>=0)
    //
    //  3. Cubic may be monotonic but the resulting slope in the linear section
    //     is too close to zero (less than 1/10 of Delta0).
    //       (c < Delta0 / 10)
    //
    // All three only matter with the inflection point inside the interval (mu > 0 and eta > 0). Outside it the slope
    // of S0 goes steadily from y1d to y2d, so that S0 is monotonic.
    if mu > 0 and eta > 0 and (Delta0*omega <= 0 or (abs(aux01) < abs(
        aux02) and aux02*Delta0 >= 0) or (abs(aux01) < abs(0.1*Delta0))) then
      // NOT monotonic using plain cubic S0, use piecewise function S0 tilde instead
      c := aux01;
      // Avoid saddle points that are co-monotonic but lead to integrator contraction
      if abs(c) < abs(aux02) and aux02*Delta0 >= 0 then
        c := aux02;
      end if;
      if abs(c) < abs(0.1*Delta0) then
        c := 0.1*Delta0;
      end if;
      theta0 := (y1d*mu +y2d *eta)/h0;
      if abs(theta0 - c) < 1e-6*abs(c) then
        // Slightly reduce c in order to avoid ill-posed problem
        c := (1 - 1e-6)*theta0;
      end if;
      rho := 3*(Delta0 - c)/(theta0 - c);
      mu_tilde := rho*mu;
      eta_tilde := rho*eta;
      xi1 :=x1  + mu_tilde;
      xi2 :=x2  - eta_tilde;
      // The floor avoids a division by zero. On a short interval it follows the length, else it would break the curve
      a1 := (y1d - c)/max(mu_tilde^2, 100*Modelica.Constants.eps*min(1, h0^2));
      a2 := (y2d - c)/max(eta_tilde^2, 100*Modelica.Constants.eps*min(1, h0^2));
      const12 :=y1  - a1/3*(x1 - xi1)^3 - c*x1;
      const3 :=y2  - a2/3*(x2 - xi2)^3 - c*x2;
      // Do actual interpolation
      if (x < xi1) then
        y := a1/3*(x - xi1)^3 + c*x + const12;
      elseif (x < xi2) then
        y := c*x + const12;
      else
        y := a2/3*(x - xi2)^3 + c*x + const3;
      end if;
    else
      // Cubic S0 is monotonic, use it as is
      y :=y1  + (x-x1)*(y1d + (x-x1)/h0*( (-2*y1d-y2d+3*Delta0) + (x-x1)*(y1d+y2d-2*Delta0)/h0));
      // Provide a "dummy linear section slope" as the slope of the cubic at x:=(x0+x1)/2
      aux01 := (x1 +x2) /2;
      c := 3*(y1d +y2d  - 2*Delta0)*(aux01 -x1) ^2/h0^2 + 2*(-2*y1d -y2d  + 3*Delta0)*(aux01 -x1) /h0
         +y1d;
    end if;
  end if;
  // The functions with static head in Fluid.ClosureRelations.PressureLoss use this copy, not Modelica.Fluid.Utilities.regFun3:
  // in version 4.1.0 that one leaves the curve when it is nearly straight, and the flow of a level pipe near rest jumps
  // (test: TRANSFORMTest.Fluid.ClosureRelations.Friction_LaminarNearRest in TRANSFORM-UnitTests)
  // Inline=false: with constant points OpenModelica 1.27 otherwise evaluates the output c alone and then builds a
  // time derivative of y that does not compile (test: TRANSFORMTest.Math.RegFun3_PerformanceCurve in TRANSFORM-UnitTests)
  annotation (Inline=false, smoothOrder=1, Documentation(info="<html>
<p>Curve between two points with given values and slopes that only rises or only falls, unlike <a href=\"modelica://TRANSFORM.Math.cubicHermiteSpline\">cubicHermiteSpline</a>, which can go beyond the two values. Where one cubic would do that, the curve is a cubic, a straight line and a second cubic [Gasparo1991].</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>x1</code> must be smaller than <code>x2</code>, and the two slopes must not have opposite signs. Otherwise the run stops with a message.</li>
<li>The slopes must point the way the curve goes: with a slope against the direction from <code>y1</code> to <code>y2</code> no such curve exists, and the function does not check it.</li>
<li>With <code>y1 = y2</code> the result is this value, whatever the slopes.</li>
<li>The function is for <code>x</code> between the two points only.</li>
<li>The second output, <code>c</code>, is the slope of the straight line. It has a meaning only where there is one.</li>
</ul>
<p>The figure shows five choices of points and slopes.</p>
<p><img src=\"modelica://Modelica/Resources/Images/Fluid/Components/regFun3_a.png\" alt=\"Five curves between two points with different slopes\"/></p>
<h4>References</h4>
<p>[Gasparo1991] Gasparo, M. G. and Morandi, R. <i>Piecewise cubic monotone interpolation with assigned slopes</i>. Computing 46 (1991) 355-365.</p>
<p>Adapted from <code>Modelica.Fluid.Utilities.regFun3</code>, designed by Michael Sielemann.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Math/regFun3.html\">Smooth transitions, limits and powers</a> (web page).</p>
</html>"));
end regFun3;
