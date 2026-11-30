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

  annotation (smoothOrder=1);
end easeOut;
