within TRANSFORM.Math;
function cumulativeSum
  extends TRANSFORM.Icons.Function;
  input Real u[:];
  output Real y[size(u, 1)];
protected
  Integer n=size(u, 1);
algorithm
  y[1] := u[1];
  for i in 2:n loop
    y[i] := y[i - 1] + u[i];
  end for;
  annotation (Documentation(info="<html>
<p>Running sum of a vector: <code>y[i] = u[1] + ... + u[i]</code>. The last element is the sum of all.</p>
<p>For <code>u = {0.2,0.3,0.1}</code> the result is <code>{0.2,0.5,0.6}</code>.</p>
</html>"));
end cumulativeSum;
