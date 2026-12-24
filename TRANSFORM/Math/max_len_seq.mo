within TRANSFORM.Math;
function max_len_seq
  input Integer seed[:] = {1,0,1};
  input Integer generator[size(seed,1)+1] = {1,1,0,1};
  input Real bias = 0 "Bias to control middle value";
  output Real y[integer(2^(size(seed,1))-1)];
protected
  Integer nBit = size(seed,1);
  Integer nVal = integer(2^(nBit)-1);
  Integer seed_int[nBit+1] = cat(1,{0},seed);
  Real y_int[nVal];
algorithm
  assert(sum(abs(seed)) > 0, "seed must contain at least one 1");
  for i in 1:nVal loop
    y_int[i] :=seed_int[end];
    for j in 1:nBit loop
      seed_int[j] :=seed_int[j + 1];
    end for;
    seed_int[nBit+1] :=0;
    if seed_int[1] == 1 then
      seed_int := xor(seed_int, generator);
    end if;
  end for;
  for i in 1:nVal loop
    y[i] := y_int[i] + bias;
  end for;
  annotation (Documentation(info="<html>
<p>Sequence of the values 0 and 1 from a linear feedback shift register, to each of which <code>bias</code> is added. It has <code>2^n - 1</code> values, with <code>n</code> the length of <code>seed</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Only a primitive polynomial as <code>generator</code> gives the sequence of maximal length, in which 1 occurs once more than 0 [WikipediaLFSR]. With another one the sequence repeats sooner; the function does not check it.</li>
<li><code>generator</code> holds the coefficients of the polynomial, the highest power first: <code>{1,1,0,1}</code> is x^3 + x^2 + 1.</li>
<li><code>seed</code> selects where the sequence begins. It must contain a 1.</li>
</ul>
<h4>References</h4>
<p>[WikipediaLFSR] Wikipedia, <i>Linear-feedback shift register</i>, section \"Some polynomials for maximal LFSRs\", https://en.wikipedia.org/wiki/Linear-feedback_shift_register.</p>
</html>"));
end max_len_seq;
