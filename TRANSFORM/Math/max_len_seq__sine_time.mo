within TRANSFORM.Math;
function max_len_seq__sine_time
  "Times of change and first level of max_len_seq_sine"
  input Real weights[:]={1,1,1,1,1,1,1} "Amplitude of the cosine at each harmonic";
  input Integer harmonics[size(weights, 1)]={1,2,4,8,16,32,64} "Cycles of each cosine in the sequence";
  input Real bias = 0 "Added to both levels";
  input Boolean integralTime=true
    "= true for the times of change, false for the lengths between them";
  output Real mls_t[integer(sum(abs(diff(max_len_seq_sine(weights, harmonics)))))+ 1 + 1] "Times or lengths as fractions of the period, then the first level";
protected
  Integer nT=integer(max(harmonics)^2);
  Real mls[nT]=TRANSFORM.Math.max_len_seq_sine(weights, harmonics, bias);
  Integer nSeq=size(mls_t, 1) - 1;
  Real dt=1/nT;
  Real summation=0;
  Integer j=1;
  Real mls_t_int[nSeq];
algorithm
  for i in 1:nT - 1 loop
    if mls[i] == mls[i + 1] then
      summation := summation + dt;
    else
      mls_t_int[j] := summation;
      j := j + 1;
      summation := dt;
    end if;
  end for;
  mls_t_int[j] := 1 - sum(mls_t_int);
  if integralTime then
    for i in 1:nSeq loop
      mls_t[i] := sum(mls_t_int[1:i]);
    end for;
  else
    mls_t[1:nSeq] := mls_t_int;
  end if;
  mls_t[nSeq+1] :=mls[1];
  annotation (Documentation(info="<html>
<p>The binary sequence of <a href=\"modelica://TRANSFORM.Math.max_len_seq_sine\">max_len_seq_sine</a> as the times at which the level changes, in fractions of the period. <a href=\"modelica://TRANSFORM.Blocks.Noise.MFBS\">MFBS</a> makes a signal of it.</p>
<h4>Use</h4>
<ul>
<li>With <code>integralTime = true</code> the values rise from the first change to 1, the end of the period. With <code>false</code> they are the lengths between the changes and add up to 1.</li>
<li>The last element is not a time but the first level, <code>bias</code> or <code>1 + bias</code>. The level changes between these two at every time.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The limits of <code>max_len_seq_sine</code> for <code>weights</code> and <code>harmonics</code> hold here too. The times are multiples of <code>1/max(harmonics)^2</code>.</li>
</ul>
</html>"));
end max_len_seq__sine_time;
