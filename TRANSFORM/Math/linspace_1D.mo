within TRANSFORM.Math;
function linspace_1D
  "Create a linearly spaced 1D array and the special case when n = 1 the average is returned"
  extends TRANSFORM.Icons.Function;
  input Real x1 "Corner value x[1]";
  input Real x2 "Corner value x[end]";
  input Integer n "Array size";
  output Real y[n] "Array";
algorithm
  if n == 1 then
    y[1] := 0.5*(x1 + x2);
  else
    y := linspace(
      x1,
      x2,
      n);
  end if;
  annotation (Documentation(info="<html>
<p>Evenly spaced values from <code>x1</code> to <code>x2</code>, both included. Unlike <code>linspace</code> of the Modelica language it accepts <code>n = 1</code> and then returns the mean, for example for the start temperature of a pipe with one volume.</p>
</html>"));
end linspace_1D;
