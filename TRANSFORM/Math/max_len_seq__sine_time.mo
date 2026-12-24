within TRANSFORM.Math;
function max_len_seq__sine_time
  "Times of change and first level of a multi-frequency binary sequence"
  input Real weights[:]={1,1,1,1,1,1,1} "Amplitude of the cosine at each harmonic";
  input Integer harmonics[size(weights, 1)]={1,2,4,8,16,32,64} "Cycles of each cosine in the sequence";
  input Real bias = 0 "Added to both levels";
  input Boolean integralTime=true
    "= true for the times of change, false for the lengths between them";
  output Real mls_t[cosineSum_signChanges(weights, harmonics) + 1 + 1] "Times or lengths as fractions of the period, then the first level";
protected
  Integer nSeq=size(mls_t, 1) - 1;
  Integer n "Number of changes";
  Real t[2*max(abs(harmonics))] "Times of change";
algorithm
  (n,t) := cosineSum_signChanges(weights, harmonics);
  for i in 1:nSeq - 1 loop
    mls_t[i] := t[i];
  end for;
  mls_t[nSeq] := 1;
  if not integralTime then
    for i in nSeq:-1:2 loop
      mls_t[i] := mls_t[i] - mls_t[i - 1];
    end for;
  end if;
  mls_t[nSeq + 1] := if sum(weights) > 0 then 1 + bias else bias;
  annotation (Documentation(info="<html>
<p>Multi-frequency binary sequence as the times at which its level changes, in fractions of the period: the changes of sign of the sum of cosines that <a href=\"modelica://TRANSFORM.Math.max_len_seq_sine\">max_len_seq_sine</a> samples. <a href=\"modelica://TRANSFORM.Blocks.Noise.MFBS\">MFBS</a> makes a signal of it.</p>
<h4>Use</h4>
<ul>
<li>With <code>integralTime = true</code> the values rise from the first change to 1, the end of the period. With <code>false</code> they are the lengths between the changes and add up to 1.</li>
<li>The last element is not a time but the first level, <code>bias</code> or <code>1 + bias</code>. The level changes between these two at every time.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The weights must not add up to zero. Two changes that are extremely close can be missed; <a href=\"modelica://TRANSFORM.Math.cosineSum_signChanges\">cosineSum_signChanges</a> gives the limit.</li>
<li><code>bias</code> only shifts the levels, not the times.</li>
</ul>
</html>"));
end max_len_seq__sine_time;
