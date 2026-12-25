within TRANSFORM.Blocks.Noise;
model MFBS "Multi-frequency binary sequence"
  parameter Real amplitude=1 "Difference between the two levels";
  parameter SI.Time period "Time after which the sequence repeats";
  parameter Real offset=0 "Output before startTime, base of the signal after it";
  parameter SI.Time startTime=0 "Output = offset for time < startTime";
  extends Modelica.Blocks.Interfaces.SO;
  parameter Real bias = 0 "Added to the levels of the sequence before amplitude" annotation (Dialog(group="Sequence"));
  parameter Integer use_SetWeight = 1 "Select predefined weight or set weights manually" annotation (Dialog(group="Sequence"),choices(choice=1 "x_a: for low frequency systems", choice=2 "x_b: most efficient/uniform amplitudes",choice=3 "x_c: for high frequency systems"));
  parameter Real weights[:]=if use_SetWeight == 1 then {1,1,1,1,1,1,1} elseif use_SetWeight == 2 then {1,-1,1,-1,1,-1,1} elseif use_SetWeight == 3 then {0.5,1,1,1.2,1.8,1.8,2} else fill(0,1) "Amplitude of the cosine at each harmonic" annotation (Dialog(group="Sequence"));
  parameter Integer harmonics[size(weights, 1)]={1,2,4,8,16,32,64} "Frequencies as multiples of 1/period, one for each weight" annotation (Dialog(group="Sequence"));
  final parameter SI.Time mls_t[:]= TRANSFORM.Math.max_len_seq__sine_time(weights, harmonics, bias) "Switching times as fractions of period, then first level";
  final parameter Real mls0 = mls_t[end] "First level with bias";
protected
  Real dy;
  final parameter Integer nS=size(mls_t, 1) - 2 "Number of changes in a period";
  Integer count "Number of the current period, -1 before startTime";
  Integer i "Number of changes so far in the current period";
  Real n_time "Time since the start of the current period, in periods";
  Real n_next "Value of n_time at the next change or period";
initial algorithm
  // The loop compares the same expression as n_time, so that a run that begins with a change has it behind it
  // 1e-9: a period that begins with the run is not taken for the end of the one before
  count := max(integer((time - startTime)/period + 1e-9), -1);
  i := if count < 0 then nS else 0;
  for k in 1:nS loop
    if count >= 0 and (time - startTime)/period - count >= mls_t[k] then
      i := k;
    end if;
  end for;
  dy := amplitude*(if mod(i, 2) == 0 then mls0 else bias);
  n_next := mls_t[i+1];
algorithm
  // One list of times, in which the end of a period (mls_t[nS+1] = 1) is also the start of the next one. Not
  // sample(startTime, period), which does not work for a run that begins after startTime. n_time and not time, so that
  // the change is a state event: Dymola stops at two time events with only rounding between them
  when n_time >= pre(n_next) then
    if pre(i) < nS then
      i := pre(i) + 1;
    else
      i := 0;
      count := pre(count) + 1;
    end if;
    dy := amplitude*(if mod(i, 2) == 0 then mls0 else bias);
    n_next := mls_t[i+1];
  end when;
equation
  n_time = (time - startTime)/period - pre(count);
  assert(sum(weights) > 0 and sum(harmonics) > 0, "Unsupported weights and/or harmonics sequences specified");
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
        Line(points={{-80,-40},{-70,-40},{-70,40},{-56,40},{-56,-40},{-38,-40},{
              -38,40},{-32,40},{-32,-40},{18,-40},{18,40},{46,40},{46,-40},{66,-40}},
            color={0,0,0})}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Multi-frequency binary sequence: a signal with two levels that switches where a sum of cosines changes its sign. The cosines have the frequencies <code>harmonics/period</code> and the amplitudes <code>weights</code>. The levels follow from <code>offset</code>, <code>amplitude</code> and <code>bias</code> as in <a href=\"modelica://TRANSFORM.Blocks.Noise.PRBS\">PRBS</a>. <code>startTime</code> may lie before the start of the run, which then begins within a period.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The weights must add up to more than zero: the sequence begins with the upper level.</li>
<li>Every change is an event, and there are at most <code>2*max(harmonics)</code> of them in a period.</li>
</ul>
</html>"));
end MFBS;
