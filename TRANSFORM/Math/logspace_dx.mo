within TRANSFORM.Math;
function logspace_dx
  "Create log spaced vector and only return the spacing between points"
  input Real start "Start value";
  input Real stop "Stop value";
  input Integer n "Number of generated points";
  output Real[n-1] dx "Spacing between generated points";
protected
  Real t "Scaling value";
  Real[n] x "Logarithmically spaced vector";
algorithm
  assert((start > 0 and stop>0) or (start<0 and stop<0), "Start and stop values must both be greater or less than zero");
  if n == 1 then
    t := 0;
    x[1] := stop;
  else
    t := (stop/start)^(1/(n - 1));
    for i in 1:n loop
      x[i] := start*t^(i - 1);
    end for;
  end if;
  for i in 1:n-1 loop
    dx[i] :=x[i + 1] - x[i];
  end for;
  annotation (Documentation(info="<html>
<p>Differences between neighbors in the vector of <a href=\"modelica://TRANSFORM.Math.logspace\">logspace</a>, for example the thicknesses of layers that grow by a constant ratio.</p>
<p>For <code>start = 1</code>, <code>stop = 100</code> and <code>n = 3</code>: <code>dx = {9,90}</code>.</p>
</html>"));
end logspace_dx;
