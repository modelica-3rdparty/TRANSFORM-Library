within TRANSFORM.Math;
function max_len_seq_ternary "Pseudo random ternary sequence"
  input Integer seed[:]={0,1,2} "Start values of the shift register (-1, 0, 1), 2 is the same as -1";
  input Integer generator[size(seed, 1)]={1,2,2} "Factors of the last values, from the latest on (0, 1, 2)";
  input Real bias = 0 "Added to all levels";
  output Real y[integer(3^(size(seed, 1)) - 1)] "Sequence of the levels -1, 0 and 1, plus bias";
protected
  Integer nBit=size(seed, 1);
  Integer nVal=integer(3^(nBit) - 1);
  Integer seed_int[nBit]=seed;
  Real y_int[nVal];
algorithm
  assert(sum(abs(seed)) > 0, "seed must contain at least one 1");
  for i in 1:nVal loop
    y_int[i] := mod(sum(generator .*seed_int), 3);
    for j in 1:nBit - 1 loop
      seed_int[nBit-j+1] := seed_int[nBit-j];
    end for;
    seed_int[1] := integer(if y_int[i] == 2 then -1 else y_int[i]);
    y[i] := seed_int[1] + bias;
  end for;
  annotation (Documentation(info="<html>
<p>Pseudo random ternary sequence: the levels -1, 0 and 1 in an order that looks random but is always the same, for exciting a system in an identification test. <code>bias</code> is added to each level. A shift register of <code>n</code> digits gives <code>3^n - 1</code> values. <a href=\"modelica://TRANSFORM.Math.max_len_seq\">max_len_seq</a> has two levels.</p>
<h4>Equations</h4>
<pre>y[i] = sum(generator[j]*y[i-j] for j in 1:n) modulo 3, with -1 in place of 2</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Only certain generators give a sequence that does not repeat within <code>3^n - 1</code> values. No message says so if another one is given. <a href=\"modelica://TRANSFORM.Blocks.Noise.PRTS\">PRTS</a> has generators for 3 to 8 digits.</li>
<li>In the full sequence the second half is the first with the opposite sign, and the values without bias add up to zero.</li>
<li><code>seed[1]</code> is the latest of the values before the first one. At least one digit of the seed must not be zero.</li>
</ul>
</html>"));
end max_len_seq_ternary;
