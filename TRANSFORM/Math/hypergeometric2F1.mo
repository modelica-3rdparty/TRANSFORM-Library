within TRANSFORM.Math;
function hypergeometric2F1 "Gauss hypergeometric function 2F1(a, b; c; z)"
  //https://en.wikipedia.org/wiki/Hypergeometric_function
  input Real a "First upper parameter";
  input Real b "Second upper parameter";
  input Real c "Lower parameter";
  input Real z "Argument";
  input Integer n=10 "# of terms after the first";
  output Real y "Sum of the series";

protected
  Real term "Current term of the series";

algorithm

  y :=1;
  term :=1;
  for i in 1:n loop
    // From the term before: the products of (a)_i, (b)_i and i! alone overflow with many terms
    term :=term*((a + i - 1)*(b + i - 1)/((c + i - 1)*i)*z);
    y :=y + term;
  end for;

   annotation (Documentation(info="<html>
<p>Gauss hypergeometric function <code>2F1(a, b; c; z)</code>, as the first <code>n + 1</code> terms of its series.</p>
<h4>Equations</h4>
<pre>y = 1 + sum((a)_i*(b)_i/(c)_i*z^i/i! for i in 1:n)</pre>
<p><code>(a)_i</code> is the rising factorial, <a href=\"modelica://TRANSFORM.Math.pochhammer\">pochhammer</a>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>abs(z)</code> must be below 1: above it the terms grow without limit. Only if <code>a</code> or <code>b</code> is zero or a negative whole number does the series end by itself.</li>
<li>The closer <code>abs(z)</code> is to 1, the more terms are needed. For <code>2F1(1, 1; 2; z)</code>, <code>n = 10</code> gives a result that is 0.005 % too small at <code>z = 0.5</code> and 7 % too small at <code>z = 0.9</code>.</li>
<li><code>c</code> must not be zero or a negative whole number: the terms are then divided by zero.</li>
</ul>
</html>"));
end hypergeometric2F1;
