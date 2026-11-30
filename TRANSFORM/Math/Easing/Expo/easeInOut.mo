within TRANSFORM.Math.Easing.Expo;
function easeInOut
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

  annotation (smoothOrder=1);
end easeInOut;
