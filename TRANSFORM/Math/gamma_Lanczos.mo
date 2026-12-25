within TRANSFORM.Math;
function gamma_Lanczos
  "Gamma function using the Lanczos approximation"
  extends TRANSFORM.Icons.Function;
  input Real z "Input value for gamma(z)";
  output Real gamma "Gamma function value";
protected
  Real t;
  Real x;
  Integer plen = 8;
  Real[plen] p = {676.5203681218851, -1259.1392167224028, 771.32342877765313,
               -176.61502916214059, 12.507343278686905, -0.13857109526572012,
               9.9843695780195716e-6, 1.5056327351493116e-7};
algorithm
  if z < 0.5 then
    gamma :=pi/(sin(pi*z)*gamma_Lanczos(1.0 - z));
  else
    x :=0.99999999999980993;
    for i in 1:plen loop
      x :=x + p[i]/(z - 1.0 + i);
    end for;
    t :=z + plen - 1.5;
    if z <= 140 then
      gamma := sqrt(2.0*pi) * t^(z-0.5) * exp(-t) * x;
    else
      // t^(z-0.5) alone overflows from about z = 142
      gamma := sqrt(2.0*pi) * t^(0.5*z-0.25) * exp(-t) * t^(0.5*z-0.25) * x;
    end if;
  end if;
  annotation (Documentation(info="<html>
<p>Gamma function, which extends the factorial to real numbers: <code>gamma(n + 1) = n!</code> for a whole number <code>n</code>. It uses the approximation of Lanczos.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>At 0 and at negative whole numbers the gamma function has no value; do not call it there.</li>
<li>The largest <code>z</code> is about 171.6: beyond it the gamma function is larger than the largest number of a computer. Below about -170 the result is 0, and below about -250 the run stops.</li>
</ul>
<h4>Implementation</h4>
<p>Below 0.5 the function uses the reflection <code>gamma(z)*gamma(1 - z) = pi/sin(pi*z)</code>.</p>
<h4>References</h4>
<p>[WikipediaLanczos] Wikipedia, <i>Lanczos approximation</i>, https://en.wikipedia.org/wiki/Lanczos_approximation.</p>
</html>"));
end gamma_Lanczos;
