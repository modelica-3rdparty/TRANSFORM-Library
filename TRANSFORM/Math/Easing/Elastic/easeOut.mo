within TRANSFORM.Math.Easing.Elastic;
function easeOut "Elastic | Ease Out"
  extends PartialEasing;

protected
  Real scaledX =  x/deltax;
  Real y_int;
  // The easings.net curve has a value and slope at its gentle end. A cubic that fades to zero
  // at the other end removes them, so the curve meets the constant part without a jump or corner.
  constant Real a = 2*Modelica.Constants.pi/3;
  constant Real v = -2^(-10)*Modelica.Math.sin(-10.75*a) "easings.net value at the gentle end";
  constant Real m = -2^(-10)*(10*Modelica.Math.log(2)*Modelica.Math.sin(-10.75*a) + 10*a*Modelica.Math.cos(-10.75*a)) "easings.net slope at the gentle end";
  Real z "Progress from the gentle end, 0 to 1";

algorithm
  if scaledX <= -0.999999999 then
    y_int := 0;
  elseif scaledX >= 0.999999999 then
    y_int := 1;
  else
    z := (1 - scaledX)/2;
    y_int := 1 - (-2^(10*z - 10)*sin((10*z - 10.75)*a) - (1 - z)^2*(v + (m + 2*v)*z));
  end if;
  y := pos*y_int + (1 - y_int)*neg;

  annotation (smoothOrder=1, Documentation(info="<html>
<p>Smooth step from <code>neg</code> to <code>pos</code> in the shape of a swing that dies out, which starts abruptly and ends gently: <code>f(s) = -2^(10*s - 10)*sin((10*s - 10.75)*a) - (1 - s)^2*(v + (m + 2*v)*s), a = 2*pi/3</code>. <code>v</code> and <code>m</code> are the value and the slope of the first term at <code>s = 0</code>. <a href=\"modelica://TRANSFORM.Math.Easing.PartialEasing\">PartialEasing</a> gives the meaning of <code>s</code> and how <code>easeOut</code> uses <code>f(s)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The first term is the published curve, which starts with a small jump. The second takes this jump off, so that the step starts with value and slope zero.</li>
<li>Goes beyond <code>pos</code> by up to 37 % of the step.</li>
</ul>
<h4>References</h4>
<p>[Easings] A. Sitnik and I. Solovev, <i>Easing Functions Cheat Sheet</i>, https://easings.net.</p>
</html>"));
end easeOut;
