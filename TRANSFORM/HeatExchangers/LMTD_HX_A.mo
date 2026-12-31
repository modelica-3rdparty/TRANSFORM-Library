within TRANSFORM.HeatExchangers;
model LMTD_HX_A "Steady log mean heat exchanger model that calculates the area"
  extends TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX(
    // The temperatures follow from Q_flow0, so no solver needs the smoothing of the log mean, which would make UA too large
    final small_dT=1e-6,
    // 1 K instead of 0 lets the run go on with the warning below, not stop at a division by zero
    dT_UA=noEvent(if abs(dT_LM) > 0 then dT_LM else 1));

  input SI.Power Q_flow0=0.5e6 "Heat flow rate from side 1 to side 2" annotation(Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer alpha_1 = 800 "Side 1 heat transfer coefficient" annotation(Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer alpha_2 = 4000 "Side 2 heat transfer coefficient" annotation(Dialog(group="Inputs"));

  SI.Area surfaceArea(start=1e3) "Heat transfer area";

equation
  Q_flow = Q_flow0;
  assert(noEvent(Q_flow*dT_LM > 0 or abs(Q_flow) <= 1e-3), "UA and surfaceArea have no meaning: no heat exchanger of any size can transfer Q_flow0 = " + String(Q_flow0)
     + " W between these streams: the temperatures would cross, or the heat would flow from the cold to the hot side. The differences side 1 - side 2 at the two ends are "
     + String(sensor_T_a1.T - (if counterCurrent then sensor_T_b2.T else sensor_T_a2.T)) + " K and "
     + String(sensor_T_b1.T - (if counterCurrent then sensor_T_a2.T else sensor_T_b2.T)) + " K. Q_flow0 is positive from side 1 to side 2.",
    AssertionLevel.warning);
  // Same as UA = 1/(1/(alpha_1*A) + 1/(alpha_2*A)), written linear in the area so tools
  // solve it directly: the reciprocal form made Newton diverge from surfaceArea(start=1e3).
  UA = surfaceArea/(1/alpha_1 + 1/alpha_2);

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
<p>Steady log mean heat exchanger that calculates the area needed for a given heat flow, from a heat transfer coefficient for each side. The sign of the heat flow, where the log mean fails and how to give the pressure loss are on <a href=\"modelica://TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX\">Partial_LMTD_HX</a>.</p>
<h4>Equations</h4>
<pre>
Q_flow = UA*dT_LM
UA = surfaceArea/(1/alpha_1 + 1/alpha_2)
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Both coefficients refer to the same area, and the resistance of the wall and of fouling is not included.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatExchangers/LMTD_HX_A.html\">Heat exchanger with log mean temperature difference</a> (web page).</p>
</html>"));
end LMTD_HX_A;
