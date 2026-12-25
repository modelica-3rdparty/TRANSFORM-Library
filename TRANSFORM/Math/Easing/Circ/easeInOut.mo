within TRANSFORM.Math.Easing.Circ;
function easeInOut "Circ | Ease In & Out"
  extends PartialEasing;

protected
  Real scaledX =  x/deltax;
  Real y_int;

algorithm
  if scaledX <= -0.999999999 then
    y_int := 0;
  elseif scaledX >= 0.999999999 then
    y_int := 1;
  else
    y_int := if scaledX == 0.0 then 0.5 elseif scaledX < 0.0 then 0.5 - 0.5*sqrt(1 - (scaledX+1)^2) else 0.5 +
      0.5*sqrt(1 - (-scaledX + 1)^2);
  end if;
  y := pos*y_int + (1 - y_int)*neg;

  annotation (smoothOrder=1, Documentation(info="<html>
<p>Smooth step from <code>neg</code> to <code>pos</code> in the shape of a quarter of a circle, which starts and ends gently: <code>f(s) = 1 - sqrt(1 - s^2)</code>. <a href=\"modelica://TRANSFORM.Math.Easing.PartialEasing\">PartialEasing</a> gives the meaning of <code>s</code> and how <code>easeInOut</code> uses <code>f(s)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The slope is without limit at <code>x = 0</code>: do not use it where the derivative of the result is needed.</li>
</ul>
<h4>References</h4>
<p>[Easings] A. Sitnik and I. Solovev, <i>Easing Functions Cheat Sheet</i>, https://easings.net.</p>
</html>"));
end easeInOut;
