within TRANSFORM.Blocks;
model OffTimer_DerivativeInformed
  "Time since the input became false with a given slope of s"
  extends Modelica.Blocks.Icons.PartialBooleanBlock;

  parameter Boolean positiveDerivative(fixed=true) = true
    "= true to reset while s rises, false while s falls";

  Modelica.Blocks.Interfaces.BooleanInput u "Connector of Boolean input signal"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealOutput y "Time since the last reset"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  Modelica.Blocks.Interfaces.RealInput s "Signal whose slope is checked"
    annotation (Placement(transformation(extent={{-140,-60},{-100,-20}})));
protected
  discrete Modelica.Units.SI.Time entryTime
    "Time instant of the last reset";
initial equation
  pre(entryTime) = time;
equation

  if positiveDerivative then
    when (not u and der(s) > 0) then
      entryTime = time;
    end when;
  else
    when (not u and der(s) < 0) then
      entryTime = time;
    end when;
  end if;

  y = time - entryTime;

  annotation (
    Icon(graphics={
        Line(points={{-78,16},{-60,30},{-60,-8},{42,82},{42,-8},{72,18}}, color=
             {0,0,255}),
        Polygon(
          points={{92,-78},{70,-70},{70,-86},{92,-78}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-88,-78},{84,-78}}, color={192,192,192}),
        Line(points={{-78,60},{-78,-88}}, color={192,192,192}),
        Polygon(
          points={{-78,82},{-86,60},{-70,60},{-78,82}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-78,-34},{-58,-34},{-58,-78},{-28,-78},{-28,-34},{40,-34},
              {40,-78},{68,-78}}, color={255,0,255})}),
    defaultComponentName="offTim",
    Documentation(info="<html>
<p>Like <a href=\"modelica://TRANSFORM.Blocks.OffTimer\">OffTimer</a>, but the time is set back to zero only while the signal <code>s</code> rises, or with <code>positiveDerivative = false</code> only while it falls. The reset comes when both conditions become true together, so a change in the slope of <code>s</code> while the input is false sets the time back again. <code>s</code> must be a signal that can be differentiated.</p>
</html>", revisions="<html>
<p>Modified from IBPSA Library</p>
</html>"));
end OffTimer_DerivativeInformed;
