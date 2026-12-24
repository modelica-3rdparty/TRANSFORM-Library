within TRANSFORM.Math.Easing.Sine;
function easeIn "Sine | Ease In"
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
    y_int := 1-cos((scaledX+1)*Modelica.Constants.pi/4);
  end if;
  y := pos*y_int + (1 - y_int)*neg;

  annotation (smoothOrder=1, Documentation(info="<html>
<p>Smooth step from <code>neg</code> to <code>pos</code> in the shape of a quarter of a cosine, which starts gently and ends abruptly: <code>f(s) = 1 - cos(pi*s/2)</code>. <a href=\"modelica://TRANSFORM.Math.Easing.PartialEasing\">PartialEasing</a> gives the meaning of <code>s</code> and how <code>easeIn</code> uses <code>f(s)</code>.</p>
<h4>References</h4>
<p>[Easings] A. Sitnik and I. Solovev, <i>Easing Functions Cheat Sheet</i>, https://easings.net.</p>
</html>"));
end easeIn;
