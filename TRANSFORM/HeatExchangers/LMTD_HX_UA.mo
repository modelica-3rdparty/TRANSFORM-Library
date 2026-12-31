within TRANSFORM.HeatExchangers;
model LMTD_HX_UA "Steady log mean heat exchanger model that calculates UA"
  extends TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX(UA(start=1e5),
    // The temperatures follow from Q_flow0, so no solver needs the smoothing of the log mean, which would make UA too large
    final small_dT=1e-6,
    // 1 K instead of 0 lets the run go on with the warning below, not stop at a division by zero
    dT_UA=noEvent(if abs(dT_LM) > 0 then dT_LM else 1));

  input SI.Power Q_flow0=0.5e6 "Heat flow rate from side 1 to side 2" annotation(Dialog(group="Inputs"));

//   SIadd.NonDim epsilon "Effectiveness";

// protected
//   SI.Temperature T_max = max(max(sensor_T_a1.T,sensor_T_b1.T),max(sensor_T_a2.T,sensor_T_b2.T));
//   SI.Temperature T_min = min(min(sensor_T_a1.T,sensor_T_b1.T),min(sensor_T_a2.T,sensor_T_b2.T));
//   SI.TemperatureDifference dT_1 = abs(sensor_T_a1.T-sensor_T_b1.T);
//   SI.TemperatureDifference dT_2 = abs(sensor_T_a2.T-sensor_T_b2.T);
//   SI.TemperatureDifference dT_max = T_max - T_min;
//   SIadd.NonDim epsilon_1 = dT_1/dT_max;
//   SIadd.NonDim epsilon_2 = dT_2/dT_max;

equation
  Q_flow = Q_flow0;
  assert(noEvent(Q_flow*dT_LM > 0 or abs(Q_flow) <= 1e-3), "UA has no meaning: no heat exchanger of any size can transfer Q_flow0 = " + String(Q_flow0)
     + " W between these streams: the temperatures would cross, or the heat would flow from the cold to the hot side. The differences side 1 - side 2 at the two ends are "
     + String(sensor_T_a1.T - (if counterCurrent then sensor_T_b2.T else sensor_T_a2.T)) + " K and "
     + String(sensor_T_b1.T - (if counterCurrent then sensor_T_a2.T else sensor_T_b2.T)) + " K. Q_flow0 is positive from side 1 to side 2.",
    AssertionLevel.warning);
//   epsilon = max(epsilon_1,epsilon_2);

  annotation (defaultComponentName="lmtd_HX",Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-100,60},{100,-60}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{-88,-40},{-60,-40},{-30,0},{0,-40},{30,0},{60,-40},{88,-40}},
            color={28,108,200}),
        Line(points={{-88,40},{-30,40},{0,0},{30,40},{88,40}},     color={238,46,
              47}),
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true,showName))}),               Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Steady log mean heat exchanger that calculates the <code>UA</code> needed for a given heat flow, <code>UA = Q_flow/dT_LM</code>. The sign of the heat flow, where the log mean fails and how to give the pressure loss are on <a href=\"modelica://TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX\">Partial_LMTD_HX</a>.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatExchangers/LMTD_HX_UA.html\">Heat exchanger with log mean temperature difference</a> (web page).</p>
</html>"));
end LMTD_HX_UA;
