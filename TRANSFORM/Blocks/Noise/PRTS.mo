within TRANSFORM.Blocks.Noise;
model PRTS "Pseudo random ternary sequence"
  parameter Real amplitude=1 "Difference between neighboring levels";
  parameter SI.Frequency freqHz(start=1) "# of steps of the sequence per time";
  parameter Real offset=0 "Output before startTime, base of the signal after it";
  parameter SI.Time startTime=0 "Output = offset for time < startTime";
  extends Modelica.Blocks.Interfaces.SO;
  parameter Real bias = 0 "Added to the levels of the sequence before amplitude" annotation (Dialog(group="Sequence"));
  parameter Integer nBits = 3 "Length of the shift register, sets the sequence length"
    annotation(Dialog(group="Sequence"),
      choices(
        choice=3,
        choice=4,
        choice=5,
        choice=6,
        choice=7,
        choice=8));
  parameter Integer seed[nBits]=cat(1,{-1},fill(1,nBits-2),{0})
    "Start values of the shift register (-1, 0, 1), size = nBits"
    annotation (Dialog(group="Sequence"));
  parameter Integer generator[nBits]=
    if nBits == 3 then {1,2,2}
    elseif nBits == 4 then {2,1,1,1}
    elseif nBits == 5 then {0,2,1,1,2}
    elseif nBits == 6 then {1,1,1,0,1,1}
    elseif nBits == 7 then {2,1,1,1,1,1,2}
    elseif nBits == 8 then {2,1,2,1,2,1,1,1}
    else fill(0,nBits) "Generator of the sequence, size(generator) = nBits" annotation (Dialog(group="Sequence"));
  final parameter Real mls[integer(3^nBits - 1)]=
      TRANSFORM.Math.max_len_seq_ternary(seed, generator, bias) "Levels of one sequence with bias";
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
  annotation (defaultComponentName="sequencer",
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
        Line(points={{-80,-40},{-54,-40},{-54,40},{-44,40},{-44,0},{-20,0},{-20,
              -40},{18,-40},{18,40},{46,40},{46,-40},{66,-40}},
                                              color={0,0,0})}),  Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Pseudo random ternary sequence: like <a href=\"modelica://TRANSFORM.Blocks.Noise.PRBS\">PRBS</a>, but with the three levels -1, 0 and 1, to each of which <code>bias</code> is added before it is multiplied by <code>amplitude</code>. The sequence repeats after <code>(3^nBits - 1)/freqHz</code>.</p>
</html>"));
end PRTS;
