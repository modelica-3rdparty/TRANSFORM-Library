within TRANSFORM.Math;
function max_len_seq_sine "Multi-frequency binary sequence"
  input Real weights[:]={1,1,1,1,1,1,1} "Amplitude of the cosine at each harmonic";
  input Integer harmonics[size(weights, 1)]={1,2,4,8,16,32,64} "Cycles of each cosine in the sequence";
  input Real bias = 0 "Added to both levels";
  output Real y[integer(max(harmonics)^2)] "Sequence of the levels bias and 1 + bias";
protected
  Integer nA=size(weights, 1);
  Integer nT=integer(max(harmonics)^2);
  Real freqHz=1/(2*Modelica.Constants.pi);
  Real t[nT]=linspace(
      0,
      1,
      nT);
  Real x[nT]=zeros(nT);
algorithm
  for i in 1:nT loop
    x[i] := sum({weights[j]*cos(harmonics[j]*t[i]/freqHz) for j in 1:nA});
    y[i] := (x[i]/abs(x[i]) + 1)/2 + bias;
  end for;
  annotation (Documentation(info="<html>
<p>Multi-frequency binary sequence: samples of a signal with two levels, for exciting a system at chosen frequencies. The level is <code>1 + bias</code> where a sum of cosines is positive and <code>bias</code> where it is negative. The samples cover one period evenly, with both ends included. Despite its name it is not a sequence of maximum length; that is <a href=\"modelica://TRANSFORM.Math.max_len_seq\">max_len_seq</a>.</p>
<h4>Equations</h4>
<pre>sum(weights[j]*cos(2*pi*harmonics[j]*t) for j), t from 0 to 1</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>The weights must not add up to zero: the sum of the cosines is then zero at the start and the run stops with a division by zero.</li>
<li>There are <code>max(harmonics)^2</code> samples, so the largest harmonic must be at least 2. The changes of level lie on this grid.</li>
</ul>
</html>"));
end max_len_seq_sine;
