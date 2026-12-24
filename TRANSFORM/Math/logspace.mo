within TRANSFORM.Math;
function logspace "Create log spaced vector"
  input Real start "Start value";
  input Real stop "Stop value";
  input Integer n "Number of generated points";
  output Real[n] x "Logarithmically spaced vector";
  output Real[n-1] dx "Spacing between generated points";
protected
  Real t "Scaling value";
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
<p>Vector of <code>n</code> values from <code>start</code> to <code>stop</code> with a constant ratio between neighbors, and the differences between neighbors.</p>
<pre>x[i] = start*(stop/start)^((i - 1)/(n - 1))</pre>
<p>For <code>start = 1</code>, <code>stop = 100</code> and <code>n = 3</code>: <code>x = {1,10,100}</code> and <code>dx = {9,90}</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>start</code> and <code>stop</code> are the end values themselves, not their exponents, and must have the same sign.</li>
<li>With <code>n = 1</code> the result is <code>stop</code>.</li>
</ul>
</html>"));
end logspace;
