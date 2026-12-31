within TRANSFORM.HeatExchangers;
model LMTD_HX_Q
  "Steady log mean heat exchanger model that calculates the heat flow"
  extends TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX(Q_flow(start=1e6),
    dT_UA=dT_search(
      sensor_T_a1.T - (if counterCurrent then sensor_T_b2.T else sensor_T_a2.T),
      sensor_T_b1.T - (if counterCurrent then sensor_T_a2.T else sensor_T_b2.T),
      noEvent((if port_a1.m_flow >= 0 then sensor_T_a1.T else sensor_T_b1.T) - (if port_a2.m_flow >= 0 then sensor_T_a2.T else sensor_T_b2.T)),
      dT_LM));

  input SI.ThermalConductance UA0 "Overall heat transfer conductance" annotation(Dialog(group="Inputs"));

protected
  function dT_search "Log mean, continued beyond crossed temperatures"
    extends Modelica.Icons.Function;
    // While the solver searches, the temperatures can cross, where the log mean is 0 for any Q_flow. A line below 0 leads it back.
    // The solution never lies on the line: the heat would flow from the colder to the hotter of the arriving fluids there.
    input SI.TemperatureDifference dT_a "Temperature difference at port_a1";
    input SI.TemperatureDifference dT_b "Temperature difference at port_b1";
    input SI.TemperatureDifference dT_in "Temperature difference of the arriving fluids";
    input SI.TemperatureDifference dT_LM "Log mean of dT_a and dT_b";
    output SI.TemperatureDifference dT "dT_LM, or a value on the line if the temperatures cross";
  protected
    constant Real slope=30 "Slope of the line; below 1 it leads back too weakly, above 100 it is too steep for some start values";
  algorithm
    dT := if dT_in >= 0 and min(dT_a, dT_b) < 0 then slope*min(dT_a, dT_b)
      elseif dT_in < 0 and max(dT_a, dT_b) > 0 then slope*max(dT_a, dT_b) else dT_LM;
    annotation (smoothOrder=0);
  end dT_search;

equation
  UA = UA0;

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
<p>Steady log mean heat exchanger that calculates the heat flow from a given <code>UA</code>. The sign of the heat flow, where the log mean fails and how to give the pressure loss are on <a href=\"modelica://TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX\">Partial_LMTD_HX</a>.</p>
<p>If the start is not found, set <code>T_start_1</code> and <code>T_start_2</code> near the temperatures of the arriving fluids.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatExchangers/LMTD_HX_Q.html\">Heat exchanger with log mean temperature difference</a> (web page).</p>
</html>"));
end LMTD_HX_Q;
