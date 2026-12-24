within TRANSFORM.Math.Easing.Quint;
function easeOut "Quint | Ease Out"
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
    y_int := -(-scaledX+1)^5/32+1;
  end if;
  y := pos*y_int + (1 - y_int)*neg;

  annotation (smoothOrder=1, Documentation(info="<html>
<p>Smooth step from <code>neg</code> to <code>pos</code> in the shape of a power of five, which starts abruptly and ends gently: <code>f(s) = s^5</code>. <a href=\"modelica://TRANSFORM.Math.Easing.PartialEasing\">PartialEasing</a> gives the meaning of <code>s</code> and how <code>easeOut</code> uses <code>f(s)</code>.</p>
<h4>References</h4>
<p>[Easings] A. Sitnik and I. Solovev, <i>Easing Functions Cheat Sheet</i>, https://easings.net.</p>
</html>"));
end easeOut;
