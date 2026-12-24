within TRANSFORM.Math.Easing.Expo;
function easeInOut "Expo | Ease In & Out"
  extends PartialEasing;

protected
  Real scaledX =  x/deltax;
  Real y_int;
  // The easings.net curve has a value and slope at its gentle end. A cubic that fades to zero
  // at the other end removes them, so the curve meets the constant part without a jump or corner.
  constant Real v = 2^(-10) "easings.net value at the gentle end";
  constant Real m = 10*Modelica.Math.log(2)*v "easings.net slope at the gentle end";
  Real z "Progress from the gentle end, 0 to 1";

algorithm
  if scaledX <= -0.999999999 then
    y_int := 0;
  elseif scaledX >= 0.999999999 then
    y_int := 1;
  else
    z := if scaledX < 0.0 then scaledX + 1 else 1 - scaledX;
    y_int := (2^(10*z - 10) - (1 - z)^2*(v + (m + 2*v)*z))/2;
    if scaledX >= 0.0 then
      y_int := 1 - y_int;
    end if;
  end if;
  y := pos*y_int + (1 - y_int)*neg;

  annotation (smoothOrder=1, Documentation(info="<html>
<p>Smooth step from <code>neg</code> to <code>pos</code> in the shape of an exponential, which starts and ends gently: <code>f(s) = 2^(10*s - 10) - (1 - s)^2*(v + (m + 2*v)*s), v = 2^(-10), m = 10*ln(2)*v</code>. <a href=\"modelica://TRANSFORM.Math.Easing.PartialEasing\">PartialEasing</a> gives the meaning of <code>s</code> and how <code>easeInOut</code> uses <code>f(s)</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The first term is the published curve, which starts with a small jump. The second takes this jump off, so that the step starts with value and slope zero.</li>
</ul>
<h4>References</h4>
<p>[Easings] A. Sitnik and I. Solovev, <i>Easing Functions Cheat Sheet</i>, https://easings.net.</p>
</html>"));
end easeInOut;
