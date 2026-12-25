within TRANSFORM.Blocks.Sources;
block EasingRamp "Ramp with rounded corners"
  parameter Real height=1 "Height of the ramp, negative to go down" annotation (Evaluate=false,Dialog(groupImage="modelica://Modelica/Resources/Images/Blocks/Sources/Ramp.png"));
  parameter Modelica.Units.SI.Time duration(min=0.0, start=2)
    "Duration of the ramp, 0 for a step" annotation (Evaluate=false);
  extends Modelica.Blocks.Interfaces.SignalSource;

  parameter Real curvature = 0.5 "Rounding from 0 (none) to < 1, or more with use_RampSlope";

  parameter Boolean use_RampSlope=false
    "= true to keep slope height/duration, false to keep the times";

protected
  final parameter Real h=abs(height) "Height of the ramp before its sign";
  // For h <= duration the radius follows from the arc that ends in the middle of the ramp; for h > duration the arc may
  // take half of the duration at most.
  // With use_RampSlope the two arcs meet in the middle of the ramp at the largest radius.
  final parameter Real m_ramp=if duration > 0 then h/duration else 0 "Slope with use_RampSlope";
  final parameter Real radius_max=if use_RampSlope and m_ramp > 0 then duration*sqrt(1 + m_ramp^2)*(1 + sqrt(1 + m_ramp^2))/(2*m_ramp)
       else Modelica.Constants.inf "Largest radius";
  final parameter Real radius=min(radius_max, if h > duration then curvature*0.5*duration elseif h > 0 then curvature*((0.5*duration)^2/h +
      0.25*h) else 0) "Radius of the arcs";
  final parameter Boolean rounded=radius >= Modelica.Constants.eps "= false for the ramp of Modelica.Blocks.Sources.Ramp";
  final parameter Boolean valid=not rounded or use_RampSlope or curvature < 1 or curvature <= 1 and h < duration
    "= false if the straight part would have to be vertical";
  // Slope of the line through the middle of the ramp that touches the circle with its center at (0, radius): the root of
  // (duration^2/4 - radius^2)*m^2 + duration*(radius - h/2)*m + h*(h/4 - radius) = 0, written without a difference of
  // nearly equal numbers. With use_RampSlope the circle moves instead of the line.
  final parameter Real root=if rounded and not use_RampSlope then sqrt(max(0, duration^2 + h^2 - 4*radius*h)) else 0;
  final parameter Real m=if not rounded or not valid then 0 elseif use_RampSlope then m_ramp elseif radius <= 0.5*h then (
      duration*(0.5*h - radius) + radius*root)/(2*(0.25*duration^2 - radius^2)) else h*(2*radius - 0.5*h)/(duration*(
      radius - 0.5*h) + radius*root) "Slope of the straight part";
  final parameter Real q=sqrt(1 + m^2) "Length of the straight part per time";
  final parameter Real s=if use_RampSlope then -radius*m/(1 + q) else 0 "Start of the first arc";
  final parameter Real xi=s + radius*m/q "End of the first arc";
  final parameter Real b=if use_RampSlope then 0 else -radius*m^2/(1 + q) "Straight part at startTime";
  Real x1=time - startTime - s "Time since the start of the first arc";
  Real x2=startTime - s + duration - time "Time to the end of the last arc";

equation
  assert(valid,
    "EasingRamp: curvature must be below 1, or the straight part would have to be vertical");

  if not rounded then
    // Identical to Modelica.Blocks.Sources.Ramp
    y = offset + (if time < startTime then 0 else if time < (startTime +
      duration) then (time - startTime)*height/duration else height);
  else
    // Arc: radius - sqrt(radius^2 - x^2) = x^2/(radius + sqrt(radius^2 - x^2))
    y = offset + sign(height)*(if time <= startTime + s then 0 elseif time <= startTime + xi
       then x1^2/(radius + sqrt(max(0, radius^2 - x1^2))) elseif time <=
      startTime + duration - xi then m*(time - startTime) + b elseif time <=
      startTime - s + duration then h - x2^2/(radius + sqrt(max(0, radius^2 - x2^2))) else h);
  end if;

  annotation (
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}),
        graphics={
        Line(points={{-80,68},{-80,-80}}, color={192,192,192}),
        Polygon(
          points={{-80,90},{-88,68},{-72,68},{-80,90}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-90,-70},{82,-70}}, color={192,192,192}),
        Polygon(
          points={{90,-70},{68,-62},{68,-78},{90,-70}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Text(extent={{-150,-150},{150,-110}}, textString="duration=%duration"),
        Line(points={{31,38},{86,38}}),
        Line(
          points={{-40,-70},{-22,-70},{-14,-46}},
          color={0,0,0},
          smooth=Smooth.Bezier),
        Line(
          points={{32,38},{12,38},{6,16}},
          color={0,0,0},
          smooth=Smooth.Bezier),
        Line(
          points={{6,16},{-14,-46}},
          color={0,0,0},
          smooth=Smooth.Bezier),
        Line(points={{-81,-70},{-40,-70}})}),
    Diagram(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}}), graphics={
        Polygon(
          points={{-80,90},{-86,68},{-74,68},{-80,90}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid),
        Line(points={{-80,68},{-80,-80}}, color={95,95,95}),
        Line(points={{-90,-70},{82,-70}}, color={95,95,95}),
        Polygon(
          points={{90,-70},{68,-64},{68,-76},{90,-70}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-40,-20},{-42,-30},{-38,-30},{-40,-20}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid),
        Line(points={{-40,-20},{-40,-70}}, color={95,95,95}),
        Polygon(
          points={{-40,-70},{-42,-60},{-38,-60},{-40,-70},{-40,-70}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid),
        Text(extent={{-72,-39},{-34,-50}}, textString="offset"),
        Text(extent={{-38,-72},{6,-83}}, textString="startTime"),
        Text(extent={{-78,92},{-37,72}}, textString="y"),
        Text(extent={{70,-80},{94,-91}}, textString="time"),
        Line(points={{-20,-20},{-20,-70}}, color={95,95,95}),
        Line(points={{-17,-20},{52,-20}}, color={95,95,95}),
        Line(
          points={{50,50},{101,50}},
          color={0,0,255},
          thickness=0.5),
        Line(points={{50,50},{50,-20}}, color={95,95,95}),
        Polygon(
          points={{50,-20},{42,-18},{42,-22},{50,-20}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-20,-20},{-11,-18},{-11,-22},{-20,-20}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{50,50},{48,40},{52,40},{50,50}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{50,-20},{48,-10},{52,-10},{50,-20},{50,-20}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid),
        Text(extent={{53,23},{82,10}}, textString="height"),
        Text(extent={{-2,-21},{37,-33}}, textString="duration"),
        Line(
          points={{-20,-20},{-2,-20},{6,-6}},
          color={0,0,255},
          smooth=Smooth.Bezier,
          thickness=0.5),
        Line(points={{0,20}}, color={28,108,200}),
        Line(
          points={{26,36},{34,50},{50,50}},
          color={0,0,255},
          smooth=Smooth.Bezier,
          thickness=0.5),
        Line(
          points={{6,-6},{26,36}},
          color={0,0,255},
          smooth=Smooth.Bezier,
          thickness=0.5),
        Line(
          points={{-80,-20},{-20,-20}},
          color={0,0,255},
          thickness=0.5)}),
    Documentation(info="<html>
<p>Ramp with rounded corners: an arc of a circle, a straight part and a second arc. With <code>curvature = 0</code> it is the ramp of <code>Modelica.Blocks.Sources.Ramp</code>.</p>
<p><img src=\"modelica://Modelica/Resources/Images/Blocks/Sources/Ramp.png\" alt=\"Ramp without rounded corners\"/></p>
<h4>Use</h4>
<ul>
<li>By default the ramp starts and ends at the given times and the straight part is steeper than <code>height/duration</code>; with <code>use_RampSlope = true</code> it has that slope, and the ramp starts before <code>startTime</code> and ends later by the same time.</li>
<li>The arcs are circles in the plain numbers of output and seconds, with a radius of at most half of <code>duration</code> where <code>height</code> is the larger number. For a <code>height</code> much larger than <code>duration</code> the corners are therefore sharp again and the straight part is up to <code>1/(1 - curvature)</code> times as steep as <code>height/duration</code>. Make a ramp of height 1 and multiply it by the height wanted.</li>
</ul>
</html>"));
end EasingRamp;
