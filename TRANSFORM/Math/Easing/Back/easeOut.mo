within TRANSFORM.Math.Easing.Back;
function easeOut "Back | Ease Out"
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
    y_int := -(a*(-scaledX)^3 + b*(-scaledX)^2 + c)+1;
  end if;
  y := pos*y_int + (1 - y_int)*neg;

  annotation (smoothOrder=1, Documentation(info="<html>
<p>Smooth step from <code>neg</code> to <code>pos</code> in the shape of a cubic that runs past the end, which starts abruptly and ends gently: <code>f(s) = 4*s^3 - 3*s^2</code>. <a href=\"modelica://TRANSFORM.Math.Easing.PartialEasing\">PartialEasing</a> gives the meaning of <code>s</code> and how <code>easeOut</code> uses <code>f(s)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Goes beyond <code>pos</code> by 25 % of the step, at <code>x = 0</code>. The published curve goes beyond it by 10 %.</li>
</ul>
<h4>References</h4>
<p>[Easings] A. Sitnik and I. Solovev, <i>Easing Functions Cheat Sheet</i>, https://easings.net.</p>
</html>"));
end easeOut;
