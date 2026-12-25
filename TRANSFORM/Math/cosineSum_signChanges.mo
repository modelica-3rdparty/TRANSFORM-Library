within TRANSFORM.Math;
function cosineSum_signChanges
  "Places at which a sum of cosines with whole numbers of cycles changes its sign"
  extends TRANSFORM.Icons.Function;
  input Real weights[:] "Amplitude of each cosine";
  input Integer harmonics[size(weights, 1)] "Cycles of each cosine in the period";
  output Integer n "Number of changes in one period";
  output Real t[2*max(abs(harmonics))]
    "Places of the changes as fractions of the period, rising; 0 after the first n";
protected
  constant Real pi2=2*Modelica.Constants.pi;
  Integer nA=size(weights, 1);
  Real wMax=0 "Sum of the magnitudes of the weights";
  Real slope=0 "Largest possible slope of the sum";
  Real dt_min "Smallest step";
  Real x "Sum at t_i";
  Real t_i=0 "Place up to which the search has come";
  Real t_a=0 "Place before the change";
  Real t_b "Place after the change";
  Boolean up "= true where the sum was positive last";
algorithm
  assert(max(abs(harmonics)) > 0, "cosineSum_signChanges: at least one harmonic must not be zero");
  t := zeros(size(t, 1));
  n := 0;
  x := 0;
  for j in 1:nA loop
    x := x + weights[j];
    wMax := wMax + abs(weights[j]);
    slope := slope + pi2*abs(weights[j]*harmonics[j]);
  end for;
  assert(abs(x) > 1e-12*wMax, "cosineSum_signChanges: the weights must not add up to zero");
  up := x > 0;
  dt_min := 2e-5/size(t, 1);

  // The sum cannot reach zero within abs(x)/slope of a place where it is x, so a step of this length misses no change. The
  // second half of the period is the mirror image of the first.
  while t_i < 0.5 and slope > 0 loop
    // The search for the place begins where the sum was last clearly not zero
    if abs(x) > 1e-12*wMax then
      t_a := t_i;
    end if;
    t_i := min(0.5, t_i + max(abs(x)/slope, dt_min));
    x := 0;
    for j in 1:nA loop
      x := x + weights[j]*cos(pi2*harmonics[j]*t_i);
    end for;
    // Below 1e-12 of the weights x is rounding: the sum only touches zero there
    if abs(x) > 1e-12*wMax and (x > 0) <> up then
      t_b := t_i;
      for k in 1:40 loop
        t[n + 1] := 0.5*(t_a + t_b);
        x := 0;
        for j in 1:nA loop
          x := x + weights[j]*cos(pi2*harmonics[j]*t[n + 1]);
        end for;
        if (x > 0) == up then
          t_a := t[n + 1];
        else
          t_b := t[n + 1];
        end if;
      end for;
      n := n + 1;
      up := not up;
      x := 0;
      t_a := t_i;
    end if;
  end while;

  for i in 1:n loop
    t[n + i] := 1 - t[n + 1 - i];
  end for;
  n := 2*n;
  annotation (Documentation(info="<html>
<p>Places in one period at which <code>sum(weights[j]*cos(2*pi*harmonics[j]*t))</code> changes its sign, for <code>t</code> from 0 to 1. <a href=\"modelica://TRANSFORM.Math.max_len_seq__sine_time\">max_len_seq__sine_time</a> makes a sequence of two levels of them.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>At least one harmonic must not be zero.</li>
<li>The weights must not add up to zero, because the sum is then zero at the start and has no sign there.</li>
<li>A place where the sum only touches zero is not a change.</li>
<li>Two changes that are closer than about <code>1e-5/max(harmonics)</code> can be missed. The level between them would last no longer than that.</li>
</ul>
<h4>Implementation</h4>
<p>The sum cannot fall to zero faster than with the slope <code>2*pi*sum(abs(weights[j]*harmonics[j]))</code>. The search therefore goes ahead by the value of the sum over this slope, and near zero by the smallest step that causes the limit above. A fixed grid could miss two changes that lie between its points. Each change is then found by halving the interval. There are at most <code>2*max(harmonics)</code> changes, because the sum is a polynomial of the degree <code>max(harmonics)</code> in <code>cos(2*pi*t)</code>.</p>
</html>"));
end cosineSum_signChanges;
