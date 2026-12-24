within TRANSFORM.Blocks.Sources;
model ExponentialDecay "Exponential decay from a start value"
  parameter SI.DecayConstant lambda=1 "Decay constant";
  parameter Real offset=0 "Output up to startTime";
  parameter Real frac = 0 "Output after infinite time as a fraction of offset";
  parameter SI.Time startTime=0 "Time at which the decay begins";
  extends Modelica.Blocks.Interfaces.SO;
equation
  //y = offset*(if time < startTime then 1 else Modelica.Math.exp(-lambda*(time-startTime)));
  //y = shift + (offset-shift)*(if time < startTime then 1 else Modelica.Math.exp(-lambda*(time-startTime)));
  //y = frac*offset + (1-frac)*offset*(if time < startTime then 1 else Modelica.Math.exp(-lambda*(time-startTime)));
  y = offset*(frac + (1-frac)*(if time < startTime then 1 else Modelica.Math.exp(-lambda*(time-startTime))));
  annotation (
    Icon(coordinateSystem(
        preserveAspectRatio=true,
        extent={{-100,-100},{100,100}}), graphics={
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
        Line(points={{-80,68},{-80,-80}}, color={192,192,192}),
        Line(
          points={{-60,58},{-56,16},{-48,-16},{-28,-34},{10,-36},{56,-36}},
          color={0,0,0},
          smooth=Smooth.Bezier),
        Line(
          points={{-60,58},{-80,58}},
          color={0,0,0},
          smooth=Smooth.Bezier),
        Line(
          points={{-80,-36},{60,-36}},
          color={175,175,175},
          smooth=Smooth.Bezier)}),
    Diagram(coordinateSystem(
        preserveAspectRatio=true,
        extent={{-100,-100},{100,100}})),
    Documentation(info="<html>
<p>Exponential decay from <code>offset</code> to <code>frac*offset</code> that begins at <code>startTime</code>:</p>
<pre>y = offset*(frac + (1 - frac)*exp(-lambda*(time - startTime)))</pre>
<p>The half-life is <code>log(2)/lambda</code>.</p>
</html>"));
end ExponentialDecay;
