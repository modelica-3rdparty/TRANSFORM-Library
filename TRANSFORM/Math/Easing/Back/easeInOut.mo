within TRANSFORM.Math.Easing.Back;
function easeInOut "Back | Ease In & Out"
  extends PartialEasing;

protected
  Real scaledX =  x/deltax;
  Real y_int;

  Real a = 0.5;
  Real b = 0.75;
  Real c = -0.25;
algorithm
  if scaledX <= -0.999999999 then
    y_int := 0;
  elseif scaledX >= 0.999999999 then
    y_int := 1;
  else
    y_int := if scaledX < 0.0 then (a*(2*(scaledX+0.5))^3 + b*(2*(scaledX+0.5))^2 + c)/2 else (-(a*(-2*(scaledX-0.5))^3 + b*(-2*(scaledX-0.5))^2 + c)+1)/2+0.5;
  end if;
  y := pos*y_int + (1 - y_int)*neg;

  annotation (smoothOrder=1, Documentation(info="<html>
<p>Smooth step from <code>neg</code> to <code>pos</code> in the shape of a cubic that runs past both ends, which starts and ends gently: <code>f(s) = 4*s^3 - 3*s^2</code>. <a href=\"modelica://TRANSFORM.Math.Easing.PartialEasing\">PartialEasing</a> gives the meaning of <code>s</code> and how <code>easeInOut</code> uses <code>f(s)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Goes beyond <code>neg</code> and <code>pos</code> by 12.5 % of the step, at <code>x = -deltax/2</code> and <code>x = deltax/2</code>. The published curve goes beyond them by 10 %.</li>
</ul>
<h4>References</h4>
<p>[Easings] A. Sitnik and I. Solovev, <i>Easing Functions Cheat Sheet</i>, https://easings.net.</p>
</html>"));
end easeInOut;
