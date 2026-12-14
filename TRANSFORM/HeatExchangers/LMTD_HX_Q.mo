within TRANSFORM.HeatExchangers;
model LMTD_HX_Q
  "Steady log mean heat exchanger model that calculates the heat flow"
  extends TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX(Q_flow(start=1e6));

  input SI.ThermalConductance UA0 "Overall heat transfer conductance" annotation(Dialog(group="Inputs"));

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
<p>Steady log mean heat exchanger that calculates the heat flow from a given <code>UA</code>. Which side is the hot one and where the log mean fails is on <a href=\"modelica://TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX\">Partial_LMTD_HX</a>.</p>
</html>"));
end LMTD_HX_Q;
