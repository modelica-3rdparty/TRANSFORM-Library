within TRANSFORM.HeatExchangers;
model LMTD_HX_A "Steady log mean heat exchanger model that calculates the area"
  extends TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX;

  input SI.Power Q_flow0=0.5e6 "Heat flow rate from side 1 to side 2" annotation(Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer alpha_1 = 800 "Side 1 heat transfer coefficient" annotation(Dialog(group="Inputs"));
  input SI.CoefficientOfHeatTransfer alpha_2 = 4000 "Side 2 heat transfer coefficient" annotation(Dialog(group="Inputs"));

  SI.Area surfaceArea(start=1e3) "Heat transfer area";

equation
  Q_flow = Q_flow0;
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
<p>Steady log mean heat exchanger that calculates the area needed for a given heat flow, from a heat transfer coefficient for each side. Which side is the hot one and where the log mean fails is on <a href=\"modelica://TRANSFORM.HeatExchangers.BaseClasses.Partial_LMTD_HX\">Partial_LMTD_HX</a>.</p>
<h4>Equations</h4>
<pre>
Q_flow = UA*dT_LM
UA = surfaceArea/(1/alpha_1 + 1/alpha_2)
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Both coefficients refer to the same area, and the resistance of the wall and of fouling is not included.</li>
</ul>
</html>"));
end LMTD_HX_A;
