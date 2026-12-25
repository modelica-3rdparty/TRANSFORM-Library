within TRANSFORM.Blocks.Noise;
model PRBS "Pseudo random binary sequence"
  parameter Real amplitude=1 "Difference between the two levels";
  parameter SI.Frequency freqHz(start=1) "# of steps of the sequence per time";
  parameter Real offset=0 "Output before startTime, base of the signal after it";
  parameter SI.Time startTime=0 "Output = offset for time < startTime";
  extends Modelica.Blocks.Interfaces.SO;
  parameter Real bias = 0 "Added to the levels of the sequence before amplitude" annotation (Dialog(group="Sequence"));
  parameter Integer nBits = 3 "Length of the shift register, sets the sequence length"
    annotation(Dialog(group="Sequence"),
      choices(
        choice=2,
        choice=3,
        choice=4,
        choice=5,
        choice=6,
        choice=7,
        choice=8,
        choice=9,
        choice=10,
        choice=11,
        choice=12,
        choice=13,
        choice=14,
        choice=15));
  parameter Integer seed[nBits]=cat(1,{1},fill(0,nBits-2),{1})
    "Start values of the shift register (0, 1), size(seed) = nBits"
    annotation (Dialog(group="Sequence"));
  parameter Integer generator[nBits+1]=
    if nBits == 2 then {1,1,1}
    elseif nBits == 3 then {1,1,0,1}
    elseif nBits == 4 then {1,1,0,0,1}
    elseif nBits == 5 then {1,0,1,0,0,1}
    elseif nBits == 6 then {1,1,0,0,0,0,1}
    elseif nBits == 7 then {1,1,0,0,0,0,0,1}
    elseif nBits == 8 then {1,0,1,1,1,0,0,0,1}
    elseif nBits == 9 then {1,0,0,0,1,0,0,0,0,1}
    elseif nBits == 10 then {1,0,0,1,0,0,0,0,0,0,1}
    elseif nBits == 11 then {1,0,1,0,0,0,0,0,0,0,0,1}
    elseif nBits == 12 then {1,1,1,0,0,0,0,0,1,0,0,0,1}
    elseif nBits == 13 then {1,1,1,0,0,1,0,0,0,0,0,0,0,1}
    elseif nBits == 14 then {1,1,1,0,0,0,0,0,0,0,0,0,1,0,1}
    elseif nBits == 15 then {1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,1}
    else fill(0,nBits+1) "Generator of the sequence, size(generator) = nBits+1" annotation (Dialog(group="Sequence"));
  final parameter Real mls[integer(2^nBits - 1)]=
      TRANSFORM.Math.max_len_seq(seed,generator, bias) "Levels of one sequence with bias";
protected
  Real dy;
  Integer count "Number of the current step, -1 before startTime";
initial algorithm
  // 1e-9: a step that begins with the run is not taken for the end of the one before
  count := max(integer((time - startTime)*freqHz + 1e-9), -1);
  dy := amplitude*mls[mod(max(count, 0), size(mls, 1)) + 1];
algorithm
  // Not sample(startTime, ...), which does not work for a run that begins after startTime. With
  // integer() and not time >= ... the step is a state event: Dymola stops at two time events with only rounding between them
  when integer((time - startTime)*freqHz) > pre(count) then
    count := pre(count) + 1;
    dy := amplitude*mls[mod(count, size(mls, 1)) + 1];
  end when;
equation
  assert(sum(generator) > 0, "Unsupported nBits and/or generator sequence specified");
  y = offset + (if time < startTime then 0 else dy);
  annotation (
    defaultComponentName="sequencer",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Line(points={{-80,68},{-80,-80}}, color={192,192,192}),
        Line(points={{-90,-70},{68,-70}}, color={192,192,192}),
        Polygon(
          points={{90,-70},{68,-62},{68,-78},{90,-70}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-80,90},{-88,68},{-72,68},{-80,90}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-80,-40},{-22,-40},{-22,40},{-6,40},{-6,-40},{18,-40},{18,
              40},{46,40},{46,-40},{66,-40}}, color={0,0,0})}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Pseudo random binary sequence: a signal that jumps between two levels in an order that looks random but is the same in every run, for exciting a system in an identification test. <a href=\"modelica://TRANSFORM.Blocks.Noise.PRTS\">PRTS</a> has three levels, and <a href=\"modelica://TRANSFORM.Blocks.Noise.MFBS\">MFBS</a> is built from chosen harmonics.</p>
<ul>
<li>Each level lasts <code>1/freqHz</code> or a multiple of it, and the sequence repeats after <code>(2^nBits - 1)/freqHz</code>.</li>
<li>The levels are <code>offset + amplitude*bias</code> and <code>offset + amplitude*(1 + bias)</code>: with the default bias the signal lies on one side of <code>offset</code>, with <code>bias = -0.5</code> it is centered on it.</li>
<li><code>startTime</code> may lie before the start of the run. The run then begins at the step that belongs to this time.</li>
<li>The default generators give the longest sequence for each <code>nBits</code> [WikipediaLFSR]. Another generator can repeat sooner.</li>
</ul>
<h4>References</h4>
<p>[WikipediaLFSR] Wikipedia, <i>Linear-feedback shift register</i>, section \"Some polynomials for maximal LFSRs\", https://en.wikipedia.org/wiki/Linear-feedback_shift_register.</p>
</html>"));
end PRBS;
