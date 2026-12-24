within TRANSFORM.Fluid.FittingsAndResistances;
model MassTranportCoefficient "Flow model driven by the temperature difference of the ports"
  extends BaseClasses.PartialResistance;
  input Real alphaM0(unit="kg/(s.m2.K)")=0
    "Mass flow rate per area and temperature difference" annotation (Dialog(group="Inputs"));
  input SI.Area surfaceArea "Mass transfer surface area"  annotation(Dialog(group="Inputs"));
  Medium.ThermodynamicState state_a=
      Medium.setState_phX(port_a.p,
                          inStream(port_a.h_outflow),
                          inStream(port_a.Xi_outflow)) "State of the fluid arriving at port_a";
  Medium.ThermodynamicState state_b=
      Medium.setState_phX(port_b.p,
                          inStream(port_b.h_outflow),
                          inStream(port_b.Xi_outflow)) "State of the fluid arriving at port_b";
equation
  port_a.m_flow = alphaM0*surfaceArea*(Medium.temperature(state_a) - Medium.temperature(state_b));
  annotation (defaultComponentName="resistance",
        Icon(coordinateSystem(preserveAspectRatio=false), graphics={Text(
          extent={{-36,-56},{38,-64}},
          textColor={0,0,0},
          textString="alpha*A*(Ta-Tb)")}),
        Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Mass flow in proportion to the difference of the two temperatures, as for evaporation and condensation described by a coefficient. The pressures at the ports do not drive it.</p>
<h4>Equations</h4>
<pre>port_a.m_flow = alphaM0*surfaceArea*(T_a - T_b)</pre>
<p><code>T_a</code> and <code>T_b</code> are the temperatures of the fluid that would arrive at each port from the component connected there, whatever the direction of the flow.</p>
<h4>Use</h4>
<ul>
<li>Set <code>alphaM0</code>: with the default, nothing flows.</li>
<li>The pressures on the two sides must be set by the components connected there.</li>
</ul>
</html>"));
end MassTranportCoefficient;
