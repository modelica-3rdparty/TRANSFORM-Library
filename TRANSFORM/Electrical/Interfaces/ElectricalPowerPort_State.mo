within TRANSFORM.Electrical.Interfaces;
connector ElectricalPowerPort_State
  "Electrical port of a component that sets the frequency"
  extends TRANSFORM.Electrical.Interfaces.ElectricalPowerPort;
  annotation (defaultComponentName="port_b",
              Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}}), graphics={
        Ellipse(
        extent={{-40,40},{40,-40}},
        lineColor={255,0,0},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
        Text(extent={{-150,110},{150,50}}, textString="%name")}),
       Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{
            100,100}}), graphics={
        Ellipse(
          extent={{-32,26},{30,-30}},
          lineColor={255,0,0},
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
        extent={{-100,100},{100,-100}},
        lineColor={255,0,0},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid)}),
  Documentation(info="<html>
<p><a href=\"modelica://TRANSFORM.Electrical.Interfaces.ElectricalPowerPort_Flow\">ElectricalPowerPort_Flow</a> with the look of a component that sets the frequency. The sign of the power and the rule for connections are described there.</p>
</html>"));
end ElectricalPowerPort_State;
