within TRANSFORM.Math;
function pochhammer "Rising factorial q*(q + 1)*...*(q + n - 1)"
  //https://en.wikipedia.org/wiki/Hypergeometric_function
  input Real q "First factor";
  input Integer n "# of factors";
  output Real y "Rising factorial";
algorithm

  if n == 0 then
    y :=1;
  else
    y :=1;
    for i in 1:n loop
      y :=y*(q + i - 1);
    end for;
  end if;

  annotation (Documentation(info="<html>
<p>Rising factorial <code>q*(q + 1)*...*(q + n - 1)</code>, also called Pochhammer symbol. It is 1 for <code>n = 0</code>, and for <code>q = 1</code> the factorial of <code>n</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>n</code> must not be negative. The result is then 1, without a message.</li>
</ul>
</html>"));
end pochhammer;
