within TRANSFORM.Electrical.Interfaces;
connector ElectricalPowerPort_Flow
  "Electrical port of a component that sets the power"
  extends TRANSFORM.Electrical.Interfaces.ElectricalPowerPort;
  annotation (defaultComponentName="port_a",
              Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}}), graphics={Ellipse(
        extent={{-42,40},{38,-40}},
        fillColor={255,0,0},
        fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),      Text(extent={{-150,110},{150,50}},
            textString="%name")}),
       Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{
            100,100}}), graphics={Ellipse(
          extent={{-32,30},{28,-30}},
          lineColor={255,0,0},
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid), Ellipse(
        extent={{-100,100},{100,-100}},
        fillColor={255,0,0},
        fillPattern=FillPattern.Solid,
          pattern=LinePattern.None)}),
  Documentation(info="<html>
<p>Electrical connection that carries the active power <code>W</code> and the frequency <code>f</code> only: voltage, current, phases and reactive power are not modeled. As for every flow variable, <code>W</code> is positive into the component, so a source has a negative <code>W</code> at its port. Each group of connected ports needs a component that sets the frequency, such as <a href=\"modelica://TRANSFORM.Electrical.Grid\">Grid</a>, <a href=\"modelica://TRANSFORM.Electrical.Sources.FrequencySource\">FrequencySource</a> or a generator. Two components that fix it, such as two frequency sources, cannot be connected to each other.</p>
</html>"));
end ElectricalPowerPort_Flow;
