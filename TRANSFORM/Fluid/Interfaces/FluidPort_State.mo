within TRANSFORM.Fluid.Interfaces;
connector FluidPort_State
  "Generic fluid connector for defined state/non-flow variable (e.g., pressure - p)"
  extends Modelica.Fluid.Interfaces.FluidPort;
  annotation (
    defaultComponentName="port_b",
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}}), graphics={
        Ellipse(
          extent={{-40,40},{40,-40}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(extent={{-150,110},{150,50}}, textString="%name")}),
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
        graphics={
        Ellipse(
          extent={{40,20},{80,-20}},
          lineColor={0,127,255},
          fillColor={0,127,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-100,100},{100,-100}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}),
    Documentation(info="<html>
<p>Fluid connector of a component that determines the pressure at the port. Connected ports share the pressure <code>p</code>, and their mass flows <code>m_flow</code>, positive into the component, add up to zero.</p>
<ul>
<li><code>h_outflow</code>, <code>Xi_outflow</code> and <code>C_outflow</code> are those of the fluid when it leaves the component through the port. For fluid that enters, read <code>inStream(port.h_outflow)</code>; <code>actualStream(port.h_outflow)</code> follows the flow direction.</li>
<li><a href=\"modelica://TRANSFORM.Fluid.Interfaces.FluidPort_Flow\">FluidPort_Flow</a> has the same variables and differs only in its look, so the tool does not check that the right kinds are connected. <a href=\"modelica://TRANSFORM.UsersGuide.Connectors\">Connectors</a> explains which ones belong together.</li>
<li>It also connects to the ports of <code>Modelica.Fluid</code> components, if both use the same medium.</li>
</ul>
</html>"));
end FluidPort_State;
